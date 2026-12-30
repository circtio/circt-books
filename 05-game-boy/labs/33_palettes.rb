require 'circt'

# FF68 to FF6B: 64 colors, eight palettes for the background and eight
# for the objects. A color has 15 bits, in two boxes.
class Palettes < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :addr, width: 8
  input :we
  input :din, width: 8
  output :dout, width: 8
  # From the screen: object or background, palette, number
  input :paint, width: 6
  output :color, width: 15

  # Where the program writes next, and whether it goes on by itself
  wire :back_place, width: 7
  wire :front_place, width: 7
  wire :low_we
  wire :high_we
  wire :color_low, width: 8
  wire :color_high, width: 8
  wire :says_low, width: 8
  wire :says_high, width: 8
  memory :lows, depth: 64, width: 8
  memory :highs, depth: 64, width: 8
  wire :box, width: 6
  sync_write :lows, clock: :clk, enable: :low_we, addr: :box, data: :din
  sync_write :highs, clock: :clk, enable: :high_we, addr: :box, data: :din
  async_read :color_low, from: :lows, addr: :paint
  async_read :color_high, from: :highs, addr: :paint
  async_read :says_low, from: :lows, addr: :box
  async_read :says_high, from: :highs, addr: :box

  behavior do
    front = addr[1]
    here = mux(front, front_place, back_place)
    box <= cat(front, here[5..1])
    writes = we & ((addr == 0x69) | (addr == 0x6b))
    low_we <= writes & ~here[0]
    high_we <= writes & here[0]
    color <= cat(color_high[6..0], color_low)
    says = mux(here[0], says_high, says_low)
    dout <= case_select(addr, {
      0x68 => cat(back_place[6], lit(1, width: 1), back_place[5..0]),
      0x69 => says,
      0x6a => cat(front_place[6], lit(1, width: 1), front_place[5..0]),
      0x6b => says
    }, default: lit(0xff, width: 8))
  end

  sequential clock: :clk, reset: :rst,
             reset_values: {back_place: 0, front_place: 0} do
    step = lambda do |old, number|
      on = cat(old[6], (old[5..0] + old[6])[5..0])
      mux(we & (addr == number), cat(din[7], din[5..0]),
          mux(we & (addr == number + 1), on, old))
    end
    back_place <= step.(back_place, 0x68)
    front_place <= step.(front_place, 0x6a)
  end
end
