require_relative '02_pins'

wave = wire_up(GB::ChannelWave, ce: 1, timer_tick: 1)
edge(wave, reset: 1)
edge(wave, reset: 0, trigger: 1, dac_enable: 0x80, volume_reg: 0x40,
     freq_hi: 7, freq_lo: 255, wave_ram_data: 15)
raise 'mute' unless read(wave, :wave_ram_addr, :output) == [0, 0]
32.times do |step|
  edge(wave, trigger: 0)
  position = (step + 1) % 32
  sample = (position * 3) & 15
  drive(wave, wave_ram_data: sample)
  raise 'position' unless read(wave, :wave_ram_addr, :output) ==
                          [position, sample >> 1]
end

[0, 8].each do |mode|
  noise = wire_up(GB::ChannelNoise, ce: 1, timer_tick: 1)
  edge(noise, reset: 1)
  edge(noise, reset: 0, trigger: 1, envelope: 0xf0, poly_reg: mode)
  bits = 64.times.map do
    edge(noise, trigger: 0)
    noise.get_output(:output)
  end
  first = bits.index(15) + 1
  raise 'tap' unless first == (mode.zero? ? 30 : 14)
  raise 'range' unless (bits - [0, 15]).empty?
  puts "mode #{mode}, first high at timer tick #{first}"
end
