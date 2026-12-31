require_relative '24_model'
require_relative '21_desk'
require_relative '24_board'

bytes, names = assemble(<<~END, at: 0x8000_0000)
          la   t0, CALLED
          csrw mtvec, t0
          li   a0, 1
          ecall                     # a program asks for something
          li   a0, 2
          .word 0xffffffff          # that's not an instruction
          li   a0, 3
          lw   a1, 2(zero)          # not at a multiple of 4
          li   a0, 4
          la   a2, 0x60000000
          sw   a0, 0(a2)            # there's nothing there
          li   a0, 5
  DONE:   j    DONE

  # We come here whenever something has happened.
  CALLED: csrr t1, mepc
          addi t1, t1, 4            # go on behind it
          csrw mepc, t1
          addi s0, s0, 1
          mret
END

computer = Computer.new(Board, {0x8000_0000 => bytes})
puts 'where     mcause  mtval     mepc      mstatus'
until computer.look(:done_pc) == names['DONE'] && computer.look(:done) == 1
  if computer.look(:trapped) == 1
    values = %i[mcause mtval mepc].map { |name| computer.inside("csr__#{name}") }
    printf "%08x  %-6d  %08x  %08x  MIE %d, MPIE %d\n", computer.look(:done_pc), *values,
           computer.inside(:csr__mie), computer.inside(:csr__mpie)
  end
  computer.x[computer.look(:done_rd)] = computer.look(:done_value) if computer.look(:done) == 1
  computer.tick
end
puts "a0 = #{computer.x[10]}, s0 = #{computer.x[8]}"
