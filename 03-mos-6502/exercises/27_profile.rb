require_relative '../labs/27_forth'

# NEXT and the jump that it makes are at these addresses.
parts = forth
program = fill(parts)
start = (0..0x1000).find { |box| program[box, 3] == [0xa0, 0x01, 0xb1] }
finish = (start..start + 60).find { |box| program[box] == 0x4c } + 3

s = SIMULATORS::Simulator.new(PLAN, backend: :jit)
s.runner_load_memory(fill(parts.merge(assemble(TERMINAL))), 0, false)
%w[irq_n nmi_n enable ready rst].each { |pin| s.poke(pin, 1) }
s.runner_run_cycles(1)
s.poke('rst', 0)
keys = ": TEST 3000 0 DO I DUP * DROP LOOP ;\rTEST\r".bytes
inside = all = 0
20_000.times do
  s.runner_run_cycles(97)
  _, waiting, key = s.runner_read_memory(0xd000, 3, mapped: false)
  s.runner_write_memory(0xd001, [0], mapped: false) if waiting > 127
  if key == 0 && keys.any?
    s.runner_write_memory(0xd002, [keys.shift], mapped: false)
  elsif keys.empty?
    pc = s.peek('pc_out')
    all += 1
    inside += 1 if pc.between?(start, finish)
  end
end
puts format('NEXT is from %04X to %04X, and takes %d%% of the time', start, finish - 1, 100 * inside / all)
