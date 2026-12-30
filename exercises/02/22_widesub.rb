require_relative 'change'

# There's a borrow if the top bits are 0 - 1, or if they're the same and
# the answer's top bit is 1.
WIDE_SUB = <<~END
  one  = 2
  top  = 3
  a_lo = 4
  a_hi = 5
  b_lo = 6
  b_hi = 7
  d_lo = 8
  d_hi = 9
  a_no = 10
  some = 11
          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI 0x80
          STA top
          LDA a_lo
          SUB b_lo
          STA d_lo
          LDA a_hi
          SUB b_hi
          STA d_hi
          LDA a_lo         ; (not a) and b
          NOT
          STA a_no
          AND b_lo
          STA some
          LDA a_no         ; ((not a) or b) and d
          OR b_lo
          AND d_lo
          OR some
          AND top
          JZ done
          LDA d_hi
          SUB one
          STA d_hi
  done:   HLT
END

[[1000, 5], [256, 1], [0x3401, 0x12ff], [0, 1], [700, 700]].each do |a, b|
  memory = fill(0 => assemble(WIDE_SUB),
                4 => [a % 256, a / 256, b % 256, b / 256])
  match(CPU.new, memory)
  answer = memory[8] + 256 * memory[9]
  raise "#{a} - #{b} = #{answer}" unless answer == (a - b) % 65_536
end
puts 'ok'
