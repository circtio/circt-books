require 'circt/examples/gameboy'
require 'circt/sim/gates'
type = CIRCT::Examples::GameBoy::SpeedControl
ir = CIRCT::Synth::Lower.from_components([type.new('dut')], name: 'divider')
all = (1 << 64) - 1
def packed
  (0...64).sum { |i| yield(i) ? (1 << i) : 0 }
end

sim = CIRCT::Sim::Native::Netlist::Simulator.new(ir, backend: :interpreter)
begin
  raise 'need gates' unless sim.native? && ir.dffs.size == 3
  phase = Array.new(64, 0)
  32.times do |n|
    reset = n == 0 ? all : 0
    pause = packed { |i| n == (i & 7) + 3 }
    fast = packed { |i| n >= 16 && i[3] == 1 }
    {reset: reset, pause: pause, speedup: fast, clk_sys: 0,
     cart_act: packed { |i| i[4] == 1 },
     dma_on: packed { |i| i[5] == 1 }}.each do |key, value|
      sim.poke("dut.#{key}", value)
    end
    sim.evaluate
    sim.poke('dut.clk_sys', all)
    sim.tick
    64.times do |i|
      if reset[i] == 1
        phase[i] = 0
      elsif pause[i] == 0
        phase[i] = fast[i] == 1 ? 0 : (phase[i] + 1) % 8
      end
    end
    masks = [0, 4].map do |slot|
      packed { |i| pause[i] == 0 && phase[i] == slot }
    end
    actual = %w[ce ce_n ce_2x].map { |pin| sim.peek("dut.#{pin}") }
    want = [masks[0], masks[1], masks[0] | masks[1]]
    raise "step #{n}: #{actual} != #{want}" unless actual == want
  end
  puts "64 lanes, 32 edges, #{ir.gates.size} gates, #{ir.dffs.size} DFFs"
ensure
  sim.close
end
