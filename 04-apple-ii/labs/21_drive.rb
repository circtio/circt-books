require 'circt'

# A drive: a disk that turns, a head, and four magnets that move it.
# There are 35 tracks with 50,000 bits each. A bit takes 56 ticks to go
# past the head, and if it's a 1, we get a pulse in the middle.
class Drive < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :motor
  input :magnets, width: 4
  output :pulse
  output :half_track, width: 7
  wire :rest, width: 15
  wire :tick, width: 6
  wire :bit_place, width: 16
  wire :box, width: 19
  wire :byte, width: 8

  memory :surface, depth: 35 * 8192, width: 8
  sync_read :byte, from: :surface, clock: :clk, addr: :box

  behavior do
    box <= cat(half_track[6..1], bit_place[15..3])
    under = case_select(bit_place[2..0], {
      0 => byte[7], 1 => byte[6], 2 => byte[5], 3 => byte[4],
      4 => byte[3], 5 => byte[2], 6 => byte[1]
    }, default: byte[0])
    pulse <= motor & (tick == 28) & under
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    half_track: 10, rest: 0, tick: 0, bit_place: 0
  } do
    next_bit = motor & (tick == 55)
    tick <= mux(motor, mux(next_bit, lit(0, width: 6), tick + 1), tick)
    bit_place <= mux(next_bit, mux(bit_place == 49_999, lit(0, width: 16),
                                   bit_place + 1), bit_place)

    # Look at the magnets from where the head is: bit 0 is the one that
    # holds it, bit 1 pulls it inwards, and bit 3 pulls it outwards.
    pull = case_select(half_track[1..0], {
      0 => magnets,
      1 => cat(magnets[0], magnets[3..1]),
      2 => cat(magnets[1..0], magnets[3..2])
    }, default: cat(magnets[2..0], magnets[3]))
    inwards = (pull == 0b0010) & (half_track != 68)
    outwards = (pull == 0b1000) & (half_track != 0)
    move = (rest == 0) & (inwards | outwards)
    half_track <= mux(move, mux(inwards, half_track + 1, half_track - 1),
                      half_track)
    # It takes the arm more than two milliseconds to get there.
    rest <= mux(move, lit(32_767, width: 15), mux(rest == 0, rest, rest - 1))
  end
end
