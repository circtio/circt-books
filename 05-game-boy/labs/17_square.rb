require_relative '02_pins'

def pulse(sweep: false, pitch: 2047)
  s = GB::ChannelSquare.new(has_sweep: sweep)
  s.cache_combinational_behavior!(static_expressions: true)
  edge(s, reset: 1, ce: 1)
  edge(s, reset: 0, trigger: 1, envelope: 0xe1, length_duty: 0x80,
       sweep_reg: 0x11, freq_lo: pitch & 255, freq_hi: pitch >> 8)
  drive(s, trigger: 0, timer_tick: 1)
  s
end

s = pulse
raise 'startup' unless read(s, :enabled, :output) == [1, 0]
wave = 8.times.map do
  edge(s)
  s.get_output(:output)
end
raise wave.inspect unless wave == [0] * 4 + [14] * 4
edge(s, timer_tick: 0, frame_tick: 1, frame_seq: 7)
raise 'envelope' unless s.get_output(:output) == 13
edge(s, frame_tick: 0, length_load: 1, write_data: 63, freq_hi: 0x47)
edge(s, frame_tick: 1, frame_seq: 0, length_load: 0)
raise 'length' unless s.get_output(:enabled) == 0

[false, true].each do |has_sweep|
  s = pulse(sweep: has_sweep, pitch: 1024)
  edge(s, frame_tick: 1, frame_seq: 2)
  edge(s, frame_tick: 0)
  expected = has_sweep ? 0 : 1
  raise "sweep #{has_sweep}" unless s.get_output(:enabled) == expected
end
puts 'Duty, envelope 14 to 13, length expiry and sweep overflow passed.'
