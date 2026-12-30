require_relative 'pins'

class GlyphLine < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :load
  input :shift
  input :row, width: 3
  input :dl, width: 8
  input :flash_clk
  output :pixel
  wire :addr, width: 9
  wire :shape, width: 5
  wire :bits, width: 6
  wire :invert
  instance :font, Apple::CharacterROM
  port :clk => [:font, :clk]
  port :addr => [:font, :addr]
  port [:font, :dout] => :shape

  behavior do
    addr <= cat(dl[5..0], row)
    pixel <= bits[0] ^ invert
  end

  sequential clock: :clk, reset_values: { bits: 0, invert: 0 } do
    bits <= mux(load, cat(shape, lit(0, width: 1)),
                mux(shift, bits >> 1, bits))
    invert <= mux(load, ~(dl[7] | (dl[6] & flash_clk)), invert)
  end
end

def glyph_bits(code, line, flash = 0)
  g = GlyphLine.new('row')
  drive(g, clk: 0, load: 1, shift: 0, row: line, dl: code, flash_clk: flash)
  7.times.map do
    pulse(g, :clk)
    value = g.get_output(:pixel)
    drive(g, load: 0, shift: 1)
    value
  end.join
end

def video_unit
  v = Apple::VideoGenerator.new('serializer')
  drive(v, clk_14m: 0, clk_7m: 0, ax: 1, cas_n: 0,
        text_mode: 1, page2: 0, hires_mode: 0, mixed_mode: 0,
        h0: 0, va: 0, vb: 0, vc: 1, v2: 0, v4: 0, blank: 0,
        ldps_n: 0, ld194: 0, dl: 0xc1, flash_clk: 0)
  v
end

if __FILE__ == $PROGRAM_NAME
  v = video_unit
  pulse(v)
  drive(v, ldps_n: 1, ld194: 1)
  actual = 7.times.map { pulse(v); v.get_output(:video) }.join
  puts "Stock row 4 = #{actual}"
  raise 'stock lookup changed' unless actual == '0000000'
  normal = glyph_bits(0xc1, 4)
  inverse = glyph_bits(0x01, 4)
  raise 'normal' unless normal == '0111110'
  raise 'inverse' unless inverse == '1000001'
  raise 'flash' unless [glyph_bits(0x41, 4, 0), glyph_bits(0x41, 4, 1)] ==
                       [inverse, normal]
  8.times do |i|
    puts [glyph_bits(0xc2, i), glyph_bits(0xc1, i)].join('  ').tr('01', '.#')
  end
end
