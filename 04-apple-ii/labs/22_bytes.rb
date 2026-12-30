require_relative '22_card'
require_relative '../../03-mos-6502/labs/08_fast'

def bits_of(bytes) = bytes.map { |byte| format('%08b', byte) }.join

# Send bits to the card as pulses, and note each byte that it shows.
# A bit takes 56 ticks to go past, or more if the disk is too slow.
def through_card(s, bits, length: 56)
  s.poke(:rst, 1).step(:clk)
  s.poke(:rst, 0)
  shown = []
  before = 0
  bits.each_char do |bit|
    length.times do |tick|
      s.poke(:pulse, bit == '1' && tick == 28 ? 1 : 0)
      s.step(:clk).evaluate
      now = s.peek(:dout)
      shown << now if now > 127 && before < 128
      before = now
    end
  end
  shown.map { |byte| format('%02X', byte) }.join(' ')
end

if $PROGRAM_NAME == __FILE__
  with_simulator(DiskCard) do |s|
    s.poke(:device, 1).poke(:touched, 0).poke(:addr, 0x0c)
    letters = bits_of([0xd5, 0xaa, 0x96, 0xb7, 0xce, 0xff])
    puts 'D5 AA 96 B7 CE FF, from the beginning:', through_card(s, letters)
    puts 'three bits later:', through_card(s, letters[3..])
    puts 'five bits later, but after some FFs:'
    puts through_card(s, (bits_of([0xff] * 8) + letters)[5..])
    puts 'five bits later, but after FFs with two extra zeros:'
    puts through_card(s, ('1111111100' * 6 + letters)[5..])
    puts 'a disk that turns too slowly, by one part in eight:'
    puts through_card(s, '1111111100' * 6 + letters, length: 63)
    puts 'D5 C3 D5 at the right speed, and too slowly:'
    zeros = '1111111100' * 3 + bits_of([0xd5, 0xc3, 0xd5, 0xff])
    puts through_card(s, zeros), through_card(s, zeros, length: 63)
  end
end
