require_relative 'pins'
require_relative 'platform'

def returning_handler(reg, cause, epc, ret)
  [A.csrrs(reg, cause, 0), A.csrrs(reg + 1, epc, 0),
   A.addi(31, reg + 1, 4), A.csrrw(0, epc, 31), ret]
end

with_board do |_board, cpu|
  cpu.load_program([
    A.addi(1, 0, 0x100), A.csrrw(0, 0x305, 1), # mtvec
    A.addi(1, 0, 0x180), A.csrrw(0, 0x105, 1), # stvec
    A.addi(1, 0, 1 << 8), A.csrrw(0, 0x302, 1),
    A.slli(1, 1, 3), A.csrrw(0, 0x300, 1),     # MPP = S
    A.addi(1, 0, 0x40), A.csrrw(0, 0x341, 1), A.mret
  ])
  cpu.load_program([
    A.ecall, A.addi(1, 0, 0x80), A.csrrw(0, 0x141, 1),
    A.csrrw(0, 0x100, 0), A.sret
  ], 0x40)
  cpu.load_program([A.ecall, A.addi(10, 0, 42), A.jal(0, 0)], 0x80)
  cpu.load_program(returning_handler(11, 0x342, 0x341, A.mret), 0x100)
  cpu.load_program(returning_handler(13, 0x142, 0x141, A.sret), 0x180)
  changes = []
  40.times do
    mode = cpu.sim.peek('priv_mode')
    changes << [cpu.read_pc, mode] if changes.last&.last != mode
    break if cpu.read_pc == 0x88
    cpu.clock_cycle
  end
  changes.each { |pc, mode| printf "%03x %d\n", pc, mode }
  raise unless changes == [[0, 3], [0x40, 1], [0x100, 3], [0x44, 1],
                           [0x80, 0], [0x180, 1], [0x84, 0]]
  regs = (10..14).map { |i| cpu.read_reg(i) }
  p regs
  raise unless regs == [42, 9, 0x40, 8, 0x80]
end
