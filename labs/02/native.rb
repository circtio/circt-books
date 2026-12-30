require 'circt/examples/cpu8'
require 'circt/sim/rust'
require 'rhdl/codegen'
require 'rhdl/sim/native/ir/simulator'

IR8 = CIRCT::Sim::Native::IR
PLAN8 = IR8.compiled_plan(CIRCT::Examples::CPU8::CPU.to_circt_design,
                         backend: :jit)
def launch(image)
  sim = IR8::Simulator.new(PLAN8, backend: :jit)
  raise 'CPU8 runner required' unless sim.runner_kind == :cpu8bit
  sim.runner_load_memory(image, 0, false)
  sim.reset
  yield sim
ensure
  sim&.close
end

def ram_bytes(sim, start, count)
  sim.runner_read_memory(start, count, mapped: false)
end

if $PROGRAM_NAME == __FILE__
  launch([0xa0, 5, 0x2e, 0xf0]) do |s|
    13.times do |n|
      puts "#{n} #{s.peek('pc_out')} #{s.peek('state_out')} " \
           "#{s.peek('acc_out')} #{ram_bytes(s, 14, 1).first}"
      break if s.peek('halted') == 1
      s.runner_run_cycles(1)
    end
    raise 'smoke' unless s.peek('halted') == 1 && ram_bytes(s, 14, 1) == [5]
  end
end
