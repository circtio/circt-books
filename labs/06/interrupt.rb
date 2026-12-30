require_relative 'echo'
require_relative 'platform'

with_board do |_board, cpu|
  setup = [
    A.addi(1, 0, 0x100), A.csrrw(0, 0x305, 1),
    A.lui(2, 0x0c000), A.addi(3, 0, 1), A.sw(3, 2, 40),
    A.lui(4, 0x0c002), A.addi(5, 0, 1024), A.sw(5, 4, 0),
    A.lui(6, 0x0c200), A.sw(0, 6, 0),
    A.lui(11, UART >> 12), A.sb(3, 11, 1),
    A.addi(7, 0, 512), A.csrrw(0, 0x304, 7),
    A.csrrsi(0, 0x300, 8), A.jal(0, 0)
  ]
  handler = [
    A.csrrs(12, 0x342, 0), A.csrrs(13, 0x341, 0),
    A.lw(14, 6, 4), A.lbu(10, 11, 0),
    A.sb(10, 11, 0), A.sw(14, 6, 4), A.mret
  ]
  cpu.load_program(setup)
  cpu.load_program(handler, 0x100)
  cpu.run_cycles(24)
  idle = (setup.size - 1) * 4
  raise unless cpu.read_pc == idle
  cpu.uart_receive_text('Z')
  pcs = []
  24.times do
    pcs << cpu.read_pc
    cpu.clock_cycle
  end
  puts pcs.map { |pc| pc.to_s(16) }.join(' ')
  raise unless pcs.reject { |pc| pc == idle } == handler.each_index.map {
    |i| 0x100 + 4 * i
  }
  raise unless [12, 13, 14].map { |i| cpu.read_reg(i) } ==
               [0x8000_0009, idle, 10]
  raise unless cpu.uart_tx_bytes == [90] && cpu.read_pc == idle
end
