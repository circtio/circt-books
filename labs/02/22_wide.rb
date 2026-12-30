require_relative '12_cpu'
require_relative '09_asm'

# Add two sixteen-bit numbers. The carry between the bytes has to be
# worked out, because this processor doesn't keep it.
WIDE = <<~END
  one  = 2
  top  = 3
  a_lo = 4
  a_hi = 5
  b_lo = 6
  b_hi = 7
  s_lo = 8
  s_hi = 9
  both = 10
  some = 11

          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI 0x80
          STA top
          LDA a_lo         ; the low bytes
          ADD b_lo
          STA s_lo
          LDA a_hi         ; the high bytes
          ADD b_hi
          STA s_hi
          LDA a_lo         ; was there a carry between them?
          AND b_lo
          STA both
          LDA a_lo
          OR b_lo
          STA some
          LDA s_lo
          NOT
          AND some
          OR both
          AND top
          JZ done
          LDA s_hi
          ADD one
          STA s_hi
  done:   HLT
END

if $PROGRAM_NAME == __FILE__
  code = assemble(WIDE)
  [[1000, 5], [255, 1], [0x12ff, 0x3401], [65_535, 1]].each do |a, b|
    bytes = [a % 256, a / 256, b % 256, b / 256]
    memory = fill(0 => code, 4 => bytes)
    log = match(CPU.new, memory)
    sum = memory[8] + 256 * memory[9]
    puts "#{a} + #{b} = #{sum}, #{log.length} cycles"
    raise 'wrong' unless sum == (a + b) % 65_536
  end
end
