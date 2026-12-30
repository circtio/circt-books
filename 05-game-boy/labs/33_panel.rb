require_relative '02_desk'

# A panel for 32768 colors. A row waits in a small memory, and while the
# next one is on its way it's copied into the notebook, two bytes a dot.
class ColorPanel < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :dot, width: 15
  input :shift
  input :latch
  input :top
  output :write
  output :place, width: 16
  output :byte, width: 8
  wire :row_start, width: 16
  wire :count, width: 8
  wire :copied, width: 9
  wire :from, width: 8
  wire :color, width: 15
  memory :row, depth: 256, width: 15
  sync_write :row, clock: :clk, enable: :shift, addr: :count, data: :dot
  async_read :color, from: :row, addr: :from

  behavior do
    from <= copied[8..1]
    write <= (copied < 320)
    place <= row_start + copied
    byte <= mux(copied[0], cat(lit(0, width: 1), color[14..8]), color[7..0])
  end

  sequential clock: :clk, reset: :rst,
             reset_values: {row_start: 0, count: 0, copied: 511} do
    count <= mux(latch | top, lit(0, width: 8), count + shift)
    copied <= mux(latch, lit(0, width: 9), copied + (copied < 320))
    row_start <= mux(top & ~write, lit(0, width: 16),
                 mux(copied == 319, row_start + 320, row_start))
  end
end

class ColorPocket < Pocket
  def panel = ColorPanel
  # 144 rows of 160 colors with 15 bits
  def rows
    words = @s.runner_read_memory(0, 46_080, mapped: false).pack('C*').unpack('v*')
    words.each_slice(160).to_a
  end

  # Five bits each for red, green and blue, red at the bottom
  def paint(color) = [0, 5, 10].map { |i| (color >> i & 31) * 255 / 31 }
end
