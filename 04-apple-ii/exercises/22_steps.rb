require_relative '../labs/22_bytes'

with_simulator(DiskCard) do |s|
  s.poke(:device, 1).poke(:touched, 0).poke(:addr, 0x0c)
  puts 'begin at bit n of the self-sync bytes:'
  10.times do |n|
    shown = through_card(s, ('1111111100' * 8)[n..]).split
    puts "#{n}: #{shown.first(6).join(' ')}"
  end

  # How slow may the disk be for each byte?
  [0xff, 0xd5, 0xb7, 0x96, 0xe7, 0xc3, 0x81].each do |byte|
    zeros = '1111111100' * 3 + bits_of([0xd5, byte, 0xd5, 0xff])
    good = through_card(s, zeros)
    slowest = (57..90).take_while { |n| through_card(s, zeros, length: n) == good }.last
    fastest = 55.downto(40).take_while { |n| through_card(s, zeros, length: n) == good }.last
    puts format('%02X %08b  from %s to %s ticks a bit', byte, byte, fastest, slowest)
  end
end
