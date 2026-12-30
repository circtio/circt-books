require_relative '21_drive'
require_relative '../../03-mos-6502/labs/08_fast'

if $PROGRAM_NAME == __FILE__
  with_simulator(Drive) do |s|
    s.poke(:motor, 0).poke(:magnets, 0).poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate
    arm = ->(magnets, ticks) do
      s.poke(:magnets, magnets)
      ticks.times { s.step(:clk) }
      s.evaluate.peek(:half_track)
    end
    puts "at the beginning: #{s.peek(:half_track)}"

    # Turn on the magnets one after the other: 3, 0, 1, 2
    places = [3, 0, 1, 2].map { |n| arm.(1 << n, 33_000) }
    puts "inwards, four times:  #{places.join(' ')}"
    places = [1, 0, 3, 2].map { |n| arm.(1 << n, 33_000) }
    puts "outwards, four times: #{places.join(' ')}"
    puts "the magnet opposite:  #{arm.(1 << 0, 33_000)}"
    places = [3, 0, 1, 2].map { |n| arm.(1 << n, 3_000) }
    puts "inwards, but too fast: #{places.join(' ')}"
  end
end
