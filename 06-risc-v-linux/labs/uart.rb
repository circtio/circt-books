require_relative 'echo'

uart = RV::Uart.new('serial')
edge(uart, rst: 1)
drive(uart, rst: 0, addr: UART + 5, mem_read: 1, mem_write: 0,
            funct3: RV::Funct3::BYTE_U, rx_valid: 0)
raise unless uart.get_output(:read_data) == 0x60
drive(uart, rx_valid: 1, rx_data: 0)
drive(uart, clk: 1)
raise unless sample(uart, :rx_accept, :read_data) == [1, 0x61]
drive(uart, clk: 0, rx_valid: 0)
edge(uart)
raise unless uart.get_output(:read_data) == 0x61

drive(uart, addr: UART)
raise unless uart.get_output(:read_data) == 0
edge(uart)
drive(uart, addr: UART + 5)
raise unless uart.get_output(:read_data) == 0x60

def send_reg(uart, index, value)
  drive(uart, clk: 0, addr: UART + index, mem_read: 0, mem_write: 1,
              write_data: value, funct3: RV::Funct3::BYTE)
  drive(uart, clk: 1)
  pulse = sample(uart, :tx_valid, :tx_data)
  drive(uart, clk: 0, mem_write: 0)
  pulse
end

send_reg(uart, 3, 0x80)
raise unless send_reg(uart, 0, 0x41).first.zero?
send_reg(uart, 3, 0)
raise unless send_reg(uart, 0, 0x41) == [1, 0x41]
raise unless uart.get_output(:tx_valid).zero?
puts 'received 00, transmitted 41 once'
