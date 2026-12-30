require_relative 'pins'
require_relative 'platform'

fp = RV::FPRegisterFile.new('fp')
edge(fp, rst: 1)
edge(fp, rst: 0, rs1_addr: 0, rd_we: 1, rd_addr: 0, rd_data: 0x3fc0_0000)
raise unless fp.get_output(:rs1_data64) == 0xffff_ffff_3fc0_0000
edge(fp, rd_we64: 1, rd_data64: 0x3ff8_0000_0000_0000)
raise unless fp.get_output(:rs1_data64) == 0x3ff8_0000_0000_0000

with_board do |_board, cpu|
  code = [
    A.lui(1, 0x3fc00), A.fmv_w_x(1, 1), A.fclass_s(2, 1),
    A.fcvt_d_s(2, 1), A.fadd_d(3, 2, 2), A.fcvt_w_d(3, 3),
    A.addi(4, 0, 6), A.vsetvli(5, 4, 0x10),
    A.addi(6, 0, 7), A.vmv_v_x(1, 6),
    A.addi(7, 0, 2), A.vsetvli(8, 7, 0x10),
    A.vadd_vx(1, 1, 7), A.vmv_x_s(10, 1), A.jal(0, 0)
  ]
  cpu.load_program(code)
  cpu.run_cycles(code.length - 2)
  lanes = 4.times.map { |n| cpu.sim.peek("v_rs2_lane#{n}") }
  p lanes
  cpu.clock_cycle
  regs = [2, 3, 5, 8, 10].map { |i| cpu.read_reg(i) }
  p regs
  raise unless regs == [64, 2, 4, 2, 9]
  raise unless lanes == [9, 9, 7, 7]
end
