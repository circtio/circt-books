require 'circt'
require_relative '04_font'

# Turns bytes from the memory into dots. A byte is taken in at tick 5 of
# a column, and its dots are on the wire during the next column.
class Screen < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :tick, width: 4
  input :column, width: 7
  input :line, width: 9
  input :last
  input :visible
  input :flash
  input :text
  input :mixed
  input :page2
  input :hires
  input :data_in, width: 8
  output :addr, width: 16
  output :video
  wire :byte, width: 8
  wire :glyph_at, width: 9
  wire :glyph, width: 8
  wire :dots, width: 14
  wire :showing
  wire :letters
  wire :blocks
  wire :pattern, width: 4
  wire :beat, width: 2

  memory :font, depth: 512, width: 8, initial: FONT
  async_read :glyph, from: :font, addr: :glyph_at

  behavior do
    # 128 times the lowest three bits of the row, plus 40 times the others
    rows = cat(line[5..3], lit(0, width: 7))
    band = cat(lit(0, width: 3), line[7..6], line[7..6], lit(0, width: 3))
    here = rows + band + column
    letters <= text | (mixed & (line >= 160))
    # Pictures begin at 2000 or 4000, letters at 0400 or 0800.
    addr <= mux(hires & ~letters,
                cat(lit(0, width: 1), page2, ~page2, line[2..0], here[9..0]),
                cat(lit(0, width: 4), page2, ~page2, here[9..0]))

    glyph_at <= cat(byte[5..0], line[2..0])
    # A few beats of the rhythm, for the television to tune in to
    burst = ~text & (column >= 56) & (column < 60) & beat[1]
    four = case_select(beat, {0 => pattern[0], 1 => pattern[1],
                              2 => pattern[2]}, default: pattern[3])
    video <= (showing & mux(blocks, four, dots[0])) | burst
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    byte: 0, dots: 0, showing: 0, beat: 2, blocks: 0, pattern: 0
  } do
    byte <= mux(tick == 5, data_in, byte)
    # Bit 7: light on dark. If it's 0, bit 6 says that the letter flashes.
    dark = ~byte[7] & (~byte[6] | flash)
    seven = mux(letters, glyph[6..0] ^ dark.replicate(7), byte[6..0])
    doubled = cat(*6.downto(0).flat_map { |i| [seven[i], seven[i]] })
    # Bit 7 of a byte in a picture makes its dots half a dot late.
    late = ~letters & byte[7]
    dots <= mux(last, mux(late, cat(doubled[12..0], dots[0]), doubled),
                dots >> 1)
    beat <= beat + 1 # it's 0 at the first dot of each line
    showing <= mux(last, visible, showing)
    blocks <= mux(last, ~letters & ~hires, blocks)
    pattern <= mux(last, mux(line[2], byte[7..4], byte[3..0]), pattern)
  end
end
