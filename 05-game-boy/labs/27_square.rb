require 'circt'

# A voice that jumps between two levels. It has five registers.
class Square < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :reg, width: 3
  input :we
  input :din, width: 8
  # A beat of 1024 ticks for each: how long, how high, how loud
  input :beat_length
  input :beat_sweep
  input :beat_volume
  output :level, width: 4
  output :on
  output :says, width: 8

  wire :sweep, width: 7
  wire :shape, width: 2
  wire :start_volume, width: 4
  wire :louder
  wire :volume_pace, width: 3
  wire :period, width: 11
  wire :uses_length

  wire :quarter, width: 2
  wire :count, width: 11
  wire :step, width: 3
  wire :volume, width: 4
  wire :volume_count, width: 3
  wire :length, width: 7
  wire :sweep_count, width: 3

  wire :begins
  wire :has_power
  wire :far, width: 12

  behavior do
    begins <= we & (reg == 4) & din[7]
    has_power <= (start_volume != 0) | louder
    wave = case_select(shape, {
      0 => lit(0b10000000, width: 8), 1 => lit(0b10000001, width: 8),
      2 => lit(0b11100001, width: 8)
    }, default: lit(0b01111110, width: 8))
    now = local(:now, (wave >> step)[0], width: 1)
    level <= mux(on & now, volume, lit(0, width: 4))

    # Where the sweep would go next
    by = local(:by, cat(lit(0, width: 1), period >> sweep[2..0]), width: 12)
    whole = cat(lit(0, width: 1), period)
    far <= mux(sweep[3], (whole - by)[11..0], (whole + by)[11..0])

    says <= case_select(reg, {
      0 => cat(lit(1, width: 1), sweep),
      1 => cat(shape, lit(63, width: 6)),
      2 => cat(start_volume, louder, volume_pace),
      4 => cat(lit(1, width: 1), uses_length, lit(63, width: 6))
    }, default: lit(0xff, width: 8))
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    sweep: 0, shape: 0, start_volume: 0, louder: 0, volume_pace: 0,
    period: 0, uses_length: 0, quarter: 0, count: 0, step: 0, volume: 0,
    volume_count: 0, length: 0, sweep_count: 0, on: 0
  } do
    # What the program writes
    sweep <= mux(we & (reg == 0), din[6..0], sweep)
    shape <= mux(we & (reg == 1), din[7..6], shape)
    start_volume <= mux(we & (reg == 2), din[7..4], start_volume)
    louder <= mux(we & (reg == 2), din[3], louder)
    volume_pace <= mux(we & (reg == 2), din[2..0], volume_pace)
    uses_length <= mux(we & (reg == 4), din[6], uses_length)

    # The note: 11 bits that count up, every four ticks
    quarter <= quarter + 1
    full = (quarter == 3) & (count == 2047)
    count <= mux(begins | full, period, count + (quarter == 3))
    step <= step + full

    # How loud
    volume_now = (volume_count == 1) & (volume_pace != 0)
    next_volume = mux(louder, mux(volume == 15, volume, volume + 1),
                      mux(volume == 0, volume, volume - 1))
    volume <= mux(begins, start_volume,
              mux(beat_volume & volume_now, next_volume, volume))
    volume_count <= mux(begins | (beat_volume & (volume_count == 1)),
                        volume_pace, volume_count - beat_volume)

    # How long
    ends = beat_length & uses_length & (length == 1)
    length <= mux(we & (reg == 1), lit(64, width: 7) - din[5..0],
              mux(begins & (length == 0), lit(64, width: 7),
              mux(beat_length & uses_length & (length != 0), length - 1,
                  length)))

    # The sweep
    sweep_now = beat_sweep & (sweep_count == 1) & (sweep[6..4] != 0)
    sweep_count <= mux(begins | (beat_sweep & (sweep_count == 1)),
                       sweep[6..4], sweep_count - beat_sweep)
    too_high = far[11] & ~sweep[3]
    moves = sweep_now & (sweep[2..0] != 0) & ~too_high
    period <= mux(we & (reg == 3), cat(period[10..8], din),
              mux(we & (reg == 4), cat(din[2..0], period[7..0]),
              mux(moves & on, far[10..0], period)))

    on <= mux(begins, has_power,
              on & has_power & ~ends & ~(sweep_now & too_high))
  end
end
