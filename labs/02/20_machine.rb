require_relative '12_cpu'
require_relative '19_program'
require 'circt/sim/rust'
require 'rhdl/codegen'
require 'rhdl/sim/native/ir/simulator'

SIMULATORS = CIRCT::Sim::Native::IR
PLAN = SIMULATORS.compiled_plan(CPU.to_circt_design, backend: :jit)

# Our processor in the second simulator, with the memory built in.
def machine(image)
  s = SIMULATORS::Simulator.new(PLAN, backend: :jit)
  s.runner_load_memory(image, 0, false)
  s.reset
  yield s
ensure
  s.close if s
end

def boxes(s, address, how_many)
  s.runner_read_memory(address, how_many, mapped: false)
end

if $PROGRAM_NAME == __FILE__
  machine(assemble(PICTURE_PROGRAM)) do |s|
    cycles = 0
    until s.peek('halted') == 1
      s.runner_run_cycles(cycles < 6_900_000 ? 100_000 : 1)
      cycles += cycles < 6_900_000 ? 100_000 : 1
    end
    letters = boxes(s, 0x0800, 1920).pack('C*')
    rows = Array.new(24) { |n| letters[n * 80, 80] }
    puts rows, "#{cycles} cycles"
    raise 'a different picture' unless rows == picture
  end
end
