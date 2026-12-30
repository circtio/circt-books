require 'circt/examples/mos6502'
require 'circt/debug'
chip = CIRCT::Examples::MOS6502
cpu = chip::CPU.new('dut').cache_combinational_behavior!(static_expressions: true)
mem = chip::Memory.new('ram')
image = [0xa9, 0x2a, 0x85, 0x0d, 0xa9, 0, 0x85, 0x0e, 0xea]
image.each_with_index { |b, n| mem.write(0x200 + n, b) }
mem.write(14, 0x99)
mem.write(0xfffc, 0)
mem.write(0xfffd, 2)
lab = chip::Harness.new(mem, cpu: cpu)

scope = CIRCT::Debug::WaveformCapture.new
pins = %i[reg_pc addr rw sync data_out]
pins.each { |pin| scope.add_probe(cpu.outputs.fetch(pin), name: pin).disable! }
scope.start_recording
hit = nil
trigger = ->(r) { r[:rw] == 0 && r[:addr] == 14 }
bp = CIRCT::Debug::Breakpoint.new(condition: trigger) { |r| hit = r }
32.times do |n|
  cpu.set_input(:clk, 0)
  cpu.propagate
  scope.probes.each_value(&:enable!)
  scope.capture_snapshot
  scope.probes.each_value(&:disable!)
  sample = scope.probes.transform_values(&:current_value)
  break if bp.check(sample.merge(sample: n))
  lab.clock_cycle
end
scope.stop_recording
raise 'missed' unless bp.hit_count == 1 && hit[:data_out] == 0
raise 'first store' unless mem.read(13) == 42
raise 'earlier address' unless scope.probes[:addr].value_at(7) == 13
raise 'too late' unless mem.read(14) == 0x99
lab.clock_cycle
raise 'no commit' unless mem.read(14).zero?
if ENV['SHOW_SCOPE'] == '1'
  puts scope.to_vcd
else
  puts hit.inspect
  puts "samples #{scope.probes[:rw].history.size}"
end
