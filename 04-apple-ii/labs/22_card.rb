require 'circt'

# The card for the drive, in slot 6. It turns pulses into bytes.
class DiskCard < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :addr, width: 8
  input :device
  input :touched
  input :pulse
  output :magnets, width: 4
  output :motor
  output :dout, width: 8
  wire :wanted
  wire :coast, width: 24
  wire :from_rom, width: 8
  wire :since, width: 7
  wire :bits, width: 8
  wire :data, width: 8
  wire :left, width: 7

  memory :program, depth: 256, width: 8
  sync_read :from_rom, from: :program, clock: :clk, addr: :addr

  behavior do
    dout <= mux(device, data, from_rom)
    motor <= wanted | (coast != 0)
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    magnets: 0, wanted: 0, coast: 0, since: 0, bits: 0, data: 0, left: 0
  } do
    # Boxes 0 to 7 turn the magnets off and on, 8 and 9 the motor.
    one = lit(1, width: 4) << addr[2..1]
    magnets <= mux(touched & ~addr[3],
                   mux(addr[0], magnets | one, magnets & ~one), magnets)
    wanted <= mux(touched & (addr[3..1] == 0b100), addr[0], wanted)
    # When it's turned off, the motor goes on for another second.
    coast <= mux(wanted, lit(0xffffff, width: 24),
                 mux(coast == 0, coast, coast - 1))

    # A pulse is a 1. If there's none for a bit and a half, that's a 0.
    nothing = since == 83
    since <= mux(pulse, lit(0, width: 7),
                 mux(nothing, lit(28, width: 7), since + 1))
    bit_here = pulse | nothing
    more = cat(bits[6..0], pulse)

    # A byte is complete when a 1 has got to the top.
    full = bit_here & more[7]
    bits <= mux(full, lit(0, width: 8), mux(bit_here, more, bits))

    # Show it for 112 ticks. Then take its bit 7 away.
    left <= mux(full, lit(112, width: 7), mux(left == 0, left, left - 1))
    data <= mux(full, more, mux(left == 1, data & 0x7f, data))
  end
end
