require_relative 'echo'
require_relative 'platform'

with_board(:pipeline) do |_board, cpu|
  wrong_path = [A.sb(0, 11, 0), A.sb(10, 11, 0)]
  cpu.load_program(echo + wrong_path)
  cpu.uart_receive_text('G')
  pins = %w[debug_pc id_pc ex_pc stall flush_if_id flush_id_ex
            forward_a forward_b data_re data_we]
  trace = []
  40.times do
    row = pins.map { |name| cpu.sim.peek(name) }
    trace << row
    cpu.clock_cycle
    break unless cpu.uart_tx_bytes.empty?
  end
  trace.each_with_index do |row, i|
    printf "%2d %02x %02x %02x %d%d%d %d%d %d%d\n", i, *row
  end
  raise unless cpu.uart_tx_bytes == [71]
  raise unless trace.select { |r| r[3] == 1 }.map { |r| r[2] } == [4, 20]
  raise unless trace.last.values_at(2, 4, 5, 9) == [36, 1, 1, 1]
  cpu.run_cycles(40)
  raise unless cpu.uart_tx_bytes == [71]
end
