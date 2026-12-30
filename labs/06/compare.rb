require_relative 'translation'

def run_both(io)
  [:single, :pipeline].map do |type|
    with_board(type) do |board, cpu|
      install_vm(board, cpu, io: io)
      transfers = []
      96.times do
        read, write, address, data = %w[data_re data_we data_addr
                                       data_wdata].map { |n| cpu.sim.peek(n) }
        if (read | write) != 0 && (address & ~7) == UART
          transfers << [read, write, address - UART, write * (data & 255)]
        end
        cpu.clock_cycle
      end
      record = [transfers.take(5), cpu.uart_tx_bytes,
                [12, 13, 14].map { |i| cpu.read_reg(i) }]
      p [type, record]
      record
    end
  end
end

[0x43, 0xc7].each do |flags|
  single, pipeline = run_both(flags)
  raise unless single == pipeline
  outgoing = flags == 0x43 ? [] : [80]
  raise unless pipeline[1] == outgoing
end
