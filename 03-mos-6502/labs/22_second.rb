require_relative '10_bench'
require_relative '20_cpu'
require 'circt/examples/apple2'

Second = CIRCT::Examples::Apple2::CPU6502

# The other design has other names for its pins.
def run_second(s, memory, cycles)
  %i[enable nmi_n irq_n so_n reset].each { |pin| s.poke(pin, 1) }
  s.step(:clk)
  s.poke(:reset, 0).evaluate
  cycles.times.map do
    address = s.peek(:addr)
    if s.peek(:we) == 1
      row = ['W', address, s.peek(:do_out)]
      memory[address] = row[2]
    else
      row = ['R', address, memory[address]]
      s.poke(:di, row[2])
    end
    s.evaluate
    after = %i[debug_a debug_x debug_y debug_s debug_p].map { |pin| s.peek(pin) }
    s.step(:clk).evaluate
    row + after
  end
end

# Put random numbers in the registers and the flags, except for D, and
# then do one instruction.
def one_instruction(code, random)
  memory = random.bytes(65_536).bytes
  memory[0xfffc, 2] = [0x00, 0x02]
  flags = random.rand(256) & 0xf7
  memory[0x0200, 14] = [0xa2, random.rand(256), 0x9a, 0xa9, flags, 0x48, 0x28,
                        0xa9, random.rand(256), 0xa2, random.rand(256),
                        0xa0, random.rand(256), code]
  memory
end

FIRST = 21      # the cycle in which that instruction is fetched

def ours(s, memory, cycles)
  bench = Bench.new(s, memory, irq_n: 1, nmi_n: 1)
  starts = []
  rows = cycles.times.map do |i|
    starts << i if bench.sync?
    registers = bench.registers
    bench.cycle + registers
  end
  [rows, starts.find { |i| i > FIRST }]
end

# SED, SEC or CLC, LDA, and then a sum with a number
def in_tens(code, first, second)
  memory = Array.new(65_536, 0xea)
  memory[0xfffc, 2] = [0x00, 0x02]
  carry = code == 0xe9 ? 0x38 : 0x18
  memory[0x0200, 6] = [0xf8, carry, 0xa9, first, code, second]
  memory
end

if $PROGRAM_NAME == __FILE__
  random = Random.new(1)
  different = {}
  tried = 0
  with_simulator(CPU6502) do |mine|
    with_simulator(Second) do |theirs|
      MEANING.each do |code, meaning|
        10.times do
          memory = one_instruction(code, random)
          a, finish = ours(mine, memory.dup, 34)
          b = run_second(theirs, memory.dup, 34)
          tried += 1
          cycle = (FIRST...finish).find { |i| a[i][0, 3] != b[i][0, 3] }
          cycle ||= :registers if a[finish + 1][3, 5].map { |r| r & 0xef } != b[finish + 1][3, 5].map { |r| r & 0xef }
          next unless cycle

          (different[meaning] ||= []) << [cycle, a, b, memory]
        end
      end
    end
  end
  with_simulator(CPU6502) do |mine|
    with_simulator(Second) do |theirs|
      [[0x69, '+', 0x27, 0x15], [0xe9, '-', 0x42, 0x17]].each do |code, sign, first, second|
        a, = ours(mine, in_tens(code, first, second), 34)
        b = run_second(theirs, in_tens(code, first, second), 34)
        puts format('in tens %02X %s %02X: ours %02X, theirs %02X', first, sign, second, a.last[3], b.last[3])
      end
    end
  end
  puts "#{tried} trials, #{151 - different.length} of 151 instructions always the same"
  different.each do |(name, way), cases|
    cycle, a, b, = cases.first
    if cycle == :registers
      puts "#{name} #{way}: #{cases.length} of 10, only the registers"
    else
      puts format('%s %-4s: %2d of 10, cycle %d: ours %s %04X %02X, theirs %s %04X %02X',
                  name, way, cases.length, cycle - FIRST, *a[cycle][0, 3], *b[cycle][0, 3])
    end
  end
end
