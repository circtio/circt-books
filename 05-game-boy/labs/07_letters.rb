require_relative '04_land'

# The 64 letters of Volume 4 as tiles, dark on white. There, bit 0 was
# the dot on the left, and here it's bit 7.
def letter_tiles
  FONT.flat_map do |byte|
    turned = 8.times.sum { |i| byte[i] << (7 - i) }
    [turned, turned]
  end
end

# The same order as in Volume 4: @, A, B ... and then space, !, " ...
def letter_number(char) = char.ord % 64

# The landscape, the letters from tile 40 on, and the second map
def window_memory(texts)
  memory = land_memory
  memory[0x400, 1024] = letter_tiles
  memory += [0x40 + letter_number(' ')] * 1024
  texts.each_with_index do |text, row|
    text.chars.each_with_index do |char, i|
      memory[0x1c00 + 32 * row + i] = 0x40 + letter_number(char)
    end
  end
  memory
end
