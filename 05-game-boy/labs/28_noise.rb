require 'circt'

# A voice that hisses: a shift register that feeds itself
class Noise < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :reg, width: 3
  input :we
  input :din, width: 8
  input :beat_length
  input :beat_volume
  output :level, width: 4
  output :on
  output :says, width: 8

  wire :start_volume, width: 4
  wire :louder
  wire :volume_pace, width: 3
  wire :pace, width: 8
  wire :uses_length
  wire :small, width: 7
  wire :large, width: 14
  wire :bits, width: 15
  wire :volume, width: 4
  wire :volume_count, width: 3
  wire :length, width: 7
  wire :begins
  wire :has_power

  behavior do
    begins <= we & (reg == 4) & din[7]
    has_power <= (start_volume != 0) | louder
    level <= mux(on & ~bits[0], volume, lit(0, width: 4))
    says <= case_select(reg, {
      2 => cat(start_volume, louder, volume_pace), 3 => pace,
      4 => cat(lit(1, width: 1), uses_length, lit(63, width: 6))
    }, default: lit(0xff, width: 8))
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    start_volume: 0, louder: 0, volume_pace: 0, pace: 0, uses_length: 0,
    small: 0, large: 0, bits: 0, volume: 0, volume_count: 0, length: 0, on: 0
  } do
    start_volume <= mux(we & (reg == 2), din[7..4], start_volume)
    louder <= mux(we & (reg == 2), din[3], louder)
    volume_pace <= mux(we & (reg == 2), din[2..0], volume_pace)
    pace <= mux(we & (reg == 3), din, pace)
    uses_length <= mux(we & (reg == 4), din[6], uses_length)

    # 8 ticks, or 16, 32, 48 ... 112; and that doubled up to 13 times
    first = mux(pace[2..0] == 0, lit(7, width: 7),
                (cat(pace[2..0], lit(0, width: 4)) - 1)[6..0])
    small_full = small == 0
    small <= mux(small_full | begins, first, small - 1)
    large <= mux(begins, lit(0, width: 14), large + small_full)
    ones = ((lit(1, width: 14) << pace[7..4]) - 1)[13..0]
    moves = small_full & ((large & ones) == ones)

    # The new bit says whether the last two are different.
    fresh = bits[0] ^ bits[1]
    along = cat(fresh, bits[14..8], mux(pace[3], fresh, bits[7]), bits[6..1])
    bits <= mux(begins, lit(0x7fff, width: 15), mux(moves, along, bits))

    next_volume = mux(louder, mux(volume == 15, volume, volume + 1),
                      mux(volume == 0, volume, volume - 1))
    volume <= mux(begins, start_volume,
              mux(beat_volume & (volume_count == 1) & (volume_pace != 0),
                  next_volume, volume))
    volume_count <= mux(begins | (beat_volume & (volume_count == 1)),
                        volume_pace, volume_count - beat_volume)
    ends = beat_length & uses_length & (length == 1)
    length <= mux(we & (reg == 1), lit(64, width: 7) - din[5..0],
              mux(begins & (length == 0), lit(64, width: 7),
              mux(beat_length & uses_length & (length != 0), length - 1,
                  length)))
    on <= mux(begins, has_power, on & has_power & ~ends)
  end
end
