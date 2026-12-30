require_relative 'pins'
require_relative 'platform'

r = RV::AtomicReservation.new('r')
edge(r, rst: 1)
edge(r, rst: 0, set: 1, clear: 0, set_addr: 0x300)
raise unless sample(r, :valid, :addr) == [1, 0x300]
edge(r, set: 1, clear: 1, set_addr: 0x304)
raise unless sample(r, :valid, :addr) == [0, 0x304]

with_board do |_board, cpu|
  location = 0x300
  cpu.load_data([7], location)
  program = [
    A.addi(1, 0, location), A.addi(2, 0, 3),
    A.lr_w(3, 1), A.sc_w(4, 2, 1), A.sc_w(5, 2, 1),
    A.lr_w(6, 1), A.sw(2, 1, 4), A.sc_w(7, 2, 1),
    A.amoadd_w(8, 2, 1),
    A.addi(9, 0, 5), A.amocas_w(9, 2, 1), A.amocas_w(9, 2, 1),
    A.addi(2, 0, -1), A.amomin_w(10, 2, 1),
    A.amominu_w(11, 8, 1), A.jal(0, 0)
  ]
  cpu.load_program(program)
  states = []
  (program.size - 1).times do
    cpu.clock_cycle
    states << cpu.read_data_word(location)
  end
  regs = (3..11).map { |i| cpu.read_reg(i) }
  p states, regs
  raise unless states == [7, 7, 7, 3, 3, 3, 3, 3, 6, 6, 6, 3, 3, 0xffff_ffff, 3]
  raise unless regs == [7, 0, 1, 3, 1, 3, 6, 3, 0xffff_ffff]
end
