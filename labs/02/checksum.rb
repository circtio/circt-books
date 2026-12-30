require_relative 'board'
require File.expand_path('spec/support/cpu_assembler')

ENTRY8 = 0x20
BASE8 = 0x0800

def checksum(data: 0xfd, check: 3, row: 10, column: 10)
  raise RangeError unless (0...24).cover?(row) && (0...80).cover?(column)
  raise RangeError unless [data, check].all? { |b| (0..255).cover?(b) }
  high, low = (BASE8 + row * 80 + column).divmod(256)
  body = Assembler.build(ENTRY8) do |p|
    [[high, 14], [low, 15], [data, 12]].each do |value, address|
      p.instr :LDI, value
      p.instr :STA, address
    end
    p.instr :LDI, check
    p.instr :ADD, 12
    p.instr :STA, 13
    p.instr :JZ_LONG, :yes
    p.instr :LDI, 'N'.ord
    p.instr :JMP_LONG, :print
    p.label :yes
    p.instr :LDI, 'Y'.ord
    p.label :print
    p.instr :STA, [14, 15]
    p.instr :HLT
  end
  prefix = [0xf9, 0, ENTRY8] + Array.new(ENTRY8 - 3, 0)
  prefix + body
end

def verify_checksum(data: 253, check: 3, row: 10, column: 10)
  image = checksum(data: data, check: check, row: row, column: column)
  dest = BASE8 + 80 * row + column
  sum = (data + check) & 255
  char = sum.zero? ? 'Y'.ord : 'N'.ord
  hi, lo = dest.divmod(256)
  board = Board8.new('machine')
  board.install(image)
  trace = board.collect(96)
  writes = trace.select { |s| s[8] == 1 }.map { |s| [s[6], s[9]] }
  goal = [[14, hi], [15, lo], [12, data], [13, sum], [dest, char]]
  raise "strobe #{writes.inspect}" unless writes == goal
  goal.each { |addr, byte| raise 'readback' unless board.cell(addr) == byte }
  raise 'halt address' unless trace.last[0] == 0x3a
  puts format('%02X + %02X -> %02X  %04X %c  %d clocks',
              data, check, sum, dest, char, trace.size - 1)
  trace
end

if $PROGRAM_NAME == __FILE__
  code = checksum.drop(ENTRY8)
  puts code.map { |b| '%02X' % b }.join(' ')
  raise 'length' unless code.size == 27
  verify_checksum
  verify_checksum(check: 2)
  verify_checksum(data: 0, check: 0, row: 23, column: 79)
end
