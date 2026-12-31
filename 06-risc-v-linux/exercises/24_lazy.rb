require_relative '../labs/24_model'
require_relative '../labs/21_desk'
require_relative '../labs/24_board'

# The handler puts all registers into a box, does the lw byte by byte,
# writes the result into the box, and fetches everything back.
save = (1..31).map { |i| "sw x#{i}, #{4 * i}(t6)" if i != 31 }.compact.join("\n")
fetch = (1..31).map { |i| "lw x#{i}, #{4 * i}(t6)" if i != 31 }.compact.join("\n")
bytes, names = assemble(<<~END, at: 0x8000_0000)
          la   t0, CALLED
          csrw mtvec, t0
          la   t0, BOX
          csrw mscratch, t0
          la   a0, DATA
          lw   a1, 1(a0)
          lw   a2, 2(a0)
          lw   a0, 7(a0)
  DONE:   j    DONE

          .align 4
  CALLED: csrrw t6, mscratch, t6
          #{save}
          csrr s0, mscratch
          sw   s0, 124(t6)          # the old t6
          csrw mscratch, t6
          csrr s0, mepc
          lw   s1, 0(s0)            # the instruction that failed
          addi s0, s0, 4
          csrw mepc, s0
          csrr s2, mtval            # its address
          li   s3, 0
          li   s4, 4
  BYTE:   addi s4, s4, -1
          slli s3, s3, 8
          add  s5, s2, s4
          lbu  s5, 0(s5)
          or   s3, s3, s5
          bnez s4, BYTE
          srli s1, s1, 5            # bits 7 to 11, times four
          andi s1, s1, 124
          add  s1, s1, t6
          sw   s3, 0(s1)
          #{fetch}
          lw   t6, 124(t6)
          mret
  DATA:   .word 0x33221100, 0x77665544, 0xbbaa9988
  BOX:    .space 128
END
computer = Computer.new(Board, {0x8000_0000 => bytes})
computer.step until computer.look(:done_pc) == names['DONE'] && computer.look(:done) == 1
puts %w[a1 a2 a0].map { |name| format('%s = %08x', name, computer.x[REGISTERS[name]]) }.join('  ')
puts "#{computer.ticks} ticks"
