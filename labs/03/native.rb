require_relative 'pins'
require 'circt/sim/rust'

def compiled(type)
  ir = CIRCT::Sim::Native::IR
  plan = ir.compiled_plan(type.to_circt_design,
                          backend: :compile, optimize: false)
  sim = ir::Simulator.new(plan, backend: :compile)
  raise 'compiled plugin unavailable' unless sim.native?
  sim.reset
  yield sim
ensure
  sim&.close
end

if __FILE__ == $PROGRAM_NAME
  compiled(MOS::ALU) do |alu|
    {a: 0x7f, b: 1, c_in: 0, d_flag: 0, op: Dec::OP_ADC}.each do |k, v|
      alu.poke(k.to_s, v)
    end
    alu.evaluate
    flags = %w[result n z c v].map { |p| alu.peek(p) }
    raise flags.inspect unless flags == [128, 1, 0, 0, 1]
    puts flags.join(' ')
  end
end
