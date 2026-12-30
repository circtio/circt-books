require_relative '../../labs/02/20_machine'
require_relative '10_carry'

WITH_ADDRESS['JC'] = 0xf6
line = "LDA left\nADD right\nSTA sum\n"
raise 'it has moved' unless PICTURE_PROGRAM.scan(line).length == 1
careful = PICTURE_PROGRAM.sub(line, "#{line}JC outside\n")

plan = SIMULATORS.compiled_plan(WithCarry.to_circt_design, backend: :jit)
s = SIMULATORS::Simulator.new(plan, backend: :jit)
s.runner_load_memory(assemble(careful), 0, false)
s.reset
cycles = 6_900_000
s.runner_run_cycles(cycles)
until s.peek('halted') == 1
  s.runner_run_cycles(1)
  cycles += 1
end
raise 'picture' unless boxes(s, 0x0800, 1920).pack('C*') == picture.join
s.close
puts "#{cycles} cycles", 'ok'
