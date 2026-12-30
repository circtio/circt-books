require 'circt/examples/riscv'
require 'circt/sim/rust'
require 'rhdl/codegen/verilog/sim/verilog_simulator'
require 'circt/examples/riscv/hdl/ir_harness'
require File.expand_path('examples/riscv/utilities/runners/headless_runner')

def with_board(core = :single)
  board = CIRCT::Examples::RISCV::HeadlessRunner.new(
    mode: :ir, sim: :compile, core: core
  )
  cpu = board.cpu
  raise 'Need native RV32 runner' unless board.native? &&
                                         cpu.sim.runner_kind == :riscv
  yield board, cpu
ensure
  cpu&.sim&.close
end

def image(filename)
  File.join('examples', 'riscv', 'software', 'bin', filename)
end

if __FILE__ == $PROGRAM_NAME
  with_board do |board, cpu|
    puts [board.core, cpu.sim.runner_kind, cpu.clock_count].join(' ')
  end
end
