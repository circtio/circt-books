require_relative '10_bench'

# Show every cycle: the pins, and the registers at the start of it.
def show(bench, cycles, from = 0)
  puts '       pins                registers'
  (from + cycles).times do |i|
    first = bench.sync? ? '*' : ' '
    a, x, y, s, p = bench.registers
    what, address, byte = bench.cycle
    next if i < from

    puts format('%3d %s  %s %04X %02X     A=%02X X=%02X Y=%02X S=%02X P=%02X',
                i, first, what, address, byte, a, x, y, s, p)
  end
end

# Assemble a few lines and show what the processor does with them.
def try_out(program, cycles, boxes = {}, from: 0)
  memory = fill(assemble(program))
  boxes.each { |start, bytes| memory[start, bytes.length] = bytes }
  with_simulator(CPU6502) do |s|
    show(Bench.new(s, memory), cycles, from)
  end
  memory
end
