require_relative 'pins'

class VectorPort < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Behavior
  input :clk
  input :rst
  input :data, width: 8
  input :request, width: 16
  output :addr, width: 16
  output :target, width: 16
  output :load_pc
  output :phase, width: 3
  output :lo, width: 8

  sequential clock: :clk, reset: :rst, reset_values: {phase: 0, lo: 0} do
    phase <= mux(phase == 6, phase, phase + lit(1, width: 3))
    lo <= mux(phase == 4, data, lo)
  end
  behavior do
    load_pc <= (phase == 5)
    target <= cat(data, lo)
    addr <= mux(phase == 5, lit(0xfffd, width: 16), request)
  end
end

if __FILE__ == $PROGRAM_NAME
  vp = VectorPort.new('vp')
  reset(vp, request: 0xfffc, data: 0)
  6.times do |k|
    drive(vp, data: k == 5 ? 0x81 : 0x23)
    phase, addr, load, target = sample(vp, :phase, :addr, :load_pc, :target)
    raise unless phase == k && addr == (k == 5 ? 0xfffd : 0xfffc)
    raise unless load == (k == 5 ? 1 : 0)
    raise 'vector' if load == 1 && target != 0x8123
    puts format('%d %04X %d %04X', phase, addr, load, target)
    edge(vp)
  end
  edge(vp, request: 0x8123)
  raise unless sample(vp, :phase, :addr, :load_pc) == [6, 0x8123, 0]
end
