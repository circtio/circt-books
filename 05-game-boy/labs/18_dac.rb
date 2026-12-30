require_relative '02_pins'

def signed(value, width)
  value >= (1 << (width - 1)) ? value - (1 << width) : value
end

if $PROGRAM_NAME == __FILE__
  dac = wire_up(GB::AudioDac, ce: 1)
  edge(dac, reset: 1)
  [[0, 224], [7, 0], [8, -32], [15, -256]].each do |input, expected|
    edge(dac, reset: 0, sample: input, active: 1)
    raise 'level' unless signed(dac.get_output(:level), 9) == expected
  end
  100.times { edge(dac, active: 0) }
  raise 'hold' unless signed(dac.get_output(:level), 9) == -256
  edge(dac)
  raise 'release' unless signed(dac.get_output(:level), 9) == -255
  edge(dac, active: 1, remove_pops: 1)
  raise 'linear' unless signed(dac.get_output(:level), 9) == 240
  puts 'Signed conversion and 101-enable release passed.'
end
