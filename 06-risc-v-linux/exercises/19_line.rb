require_relative '../labs/18_measure'
require_relative '../labs/19_board'
require_relative '../labs/03_asm'

# A loop that calls two functions, with so many bytes between them
def time(far)
  bytes, = assemble(<<~END, at: 0x8000_0000)
          li   s0, 1000
          li   s1, 0
  AGAIN:  call ONE
          call TWO
          addi s0, s0, -1
          bnez s0, AGAIN
          li   t0, 0x100000
          sw   zero, 0(t0)
  STAY:   j    STAY
          .align 64
  ONE:    addi s1, s1, 1
          ret
          .align 64
          .space #{far - 64}
  TWO:    addi s1, s1, 2
          ret
  END
  Desk.new(Board, bytes, start: 0x8000_0000).run.ticks
end

puts "4096 bytes apart: #{time(4096)} ticks"
puts "4160 bytes apart: #{time(4160)} ticks"
