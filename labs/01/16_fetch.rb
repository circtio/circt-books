require_relative '12_clock'

class FetchPage < CIRCT::Component
  input :clk
  input :rst
  input :advance
  input :jump
  input :target, width: 16
  input :length, width: 16
  output :pc, width: 16
  output :mapped
  output :byte, width: 8
  wire :address, width: 16
  wire :slot, width: 8
  wire :hit

  instance :cursor, H::ProgramCounter, width: 16
  instance :code, H::ROM, contents: [0x1a, 0x3b, 0x3c, 0x2d, 0xf0]
  port :clk => [:cursor, :clk]
  port :rst => [:cursor, :rst]
  port :advance => [:cursor, :en]
  port :jump => [:cursor, :load]
  port :target => [:cursor, :d]
  port :length => [:cursor, :inc]
  port [:cursor, :q] => :address
  port :slot => [:code, :addr]
  port :hit => [:code, :en]
  port [:code, :dout] => :byte
  behavior do
    pc <= address
    slot <= address[7..0]
    hit <= (address[15..8] == lit(0, width: 8))
    mapped <= hit
  end
end

u = FetchPage.new('fetch')
edge(u, rst: 1, advance: 0, jump: 0, target: 0, length: 0)
check(u, pc: 0, mapped: 1, byte: 0x1a)
[0x3b, 0x3c, 0x2d, 0xf0].each_with_index do |byte, n|
  edge(u, rst: 0, advance: 1)
  check(u, pc: n + 1, byte: byte)
end
edge(u, advance: 0, length: 3)
check(u, pc: 4)
edge(u, advance: 1, jump: 1, target: 0x100)
check(u, pc: 0x100, mapped: 0, byte: 0)
edge(u, target: 0xffff)
edge(u, jump: 0, length: 2)
check(u, pc: 1, mapped: 1, byte: 0x3b)
puts 'FFFF + 2 -> 0001, byte 3B'

require 'circt/examples/cpu8'
decoder = CIRCT::Examples::CPU8::InstructionDecoder.new('decode')
patterns = [
  [0x1a, 1, 1, 0, 1, 0],
  [0x3b, 1, 1, 0, 1, 0],
  [0x3c, 1, 1, 0, 1, 0],
  [0x2d, 1, 0, 1, 0, 0],
  [0xf0, 1, 0, 0, 0, 1],
  [0x11, 2, 1, 0, 1, 0],
  [0x10, 3, 1, 0, 1, 0]
]
patterns.each do |code, len, rd, wr, save, stop|
  drive(decoder, instruction: code, zero_flag: 0)
  check(decoder, instr_length: len, mem_read: rd, mem_write: wr,
        reg_write: save, halt: stop)
  check(decoder, alu_op: H::ALU::OP_ADD) if code >> 4 == 3
  printf "%02X %d %d%d%d%d\n", code, len, rd, wr, save, stop
end
