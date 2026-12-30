require_relative 'change'

# One mistake in the decoder, and how long it takes to be found
decoder = change('09_decoder.rb', 'Decoder65', 'DecoderNoInx', [['dex | inx | tsx', 'dex | tsx']])
type = change('10_cpu.rb', 'CPU6502', 'NoInx', [['instance :decoder, Decoder65', 'instance :decoder, DecoderNoInx']])
with_simulator(type) do |s|
  side_by_side(s, can_do(10), 0, 300)
rescue RuntimeError => error
  puts error.message
end
