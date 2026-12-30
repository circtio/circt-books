require_relative 'echo'
require_relative 'platform'

with_board do |board, cpu|
  base = 0x8000_0000
  cpu.load_program(echo, base)
  board.set_pc(base)
  raise unless cpu.read_pc == base && cpu.read_inst_word(base) == echo.first
  cpu.run_cycles(3)
  cpu.uart_receive_text('Q')
  stores = []
  11.times do
    pc = cpu.read_pc - base
    wr, rd, addr = %w[data_we data_re data_addr].map { |n| cpu.sim.peek(n) }
    stores << [pc, addr] if wr == 1
    cpu.clock_cycle
    printf "%02x %d%d %08x %02x\n", pc, wr, rd, addr, cpu.read_reg(10)
  end
  raise unless stores == [[32, UART]] && cpu.uart_tx_bytes == [81]
  raise unless cpu.read_reg(10) == 81 && cpu.clock_count == 14
  cpu.uart_receive_text("ab")
  cpu.run_cycles(64)
  raise unless cpu.uart_tx_bytes.pack('C*') == 'Qab'
  puts "Qab in #{cpu.clock_count} cycles"
end
