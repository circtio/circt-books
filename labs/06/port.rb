require_relative 'echo'

class PolledPort < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :addr, width: 32
  input :write_data, width: 32
  input :mem_read
  input :mem_write
  input :funct3, width: 3
  input :rx_valid
  input :rx_data, width: 8
  output :rx_accept
  output :tx_valid
  output :tx_data, width: 8
  output :read_data, width: 32
  output :fault
  wire :full
  wire :buffer, width: 8
  wire :take
  wire :pop
  wire :send_byte

  behavior do
    data = addr == lit(UART, width: 32)
    lsr = addr == lit(UART + 5, width: 32)
    read = mem_read & ~mem_write & (funct3 == lit(4, width: 3))
    write = mem_write & ~mem_read & (funct3 == lit(0, width: 3))
    get = read & (lsr | data)
    put = write & data
    fault <= (mem_read | mem_write) & ~(get | put)
    status = cat(lit(0x30, width: 7), full)
    byte = mux(lsr, status, buffer)
    read_data <= mux(get, cat(lit(0, width: 24), byte), lit(0, width: 32))
    take <= rx_valid & ~full
    pop <= read & data & full
    send_byte <= put
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    full: 0, buffer: 0, rx_accept: 0, tx_valid: 0, tx_data: 0
  } do
    full <= take | (full & ~pop)
    buffer <= mux(take, rx_data, buffer)
    rx_accept <= take
    tx_valid <= send_byte
    tx_data <= mux(send_byte, write_data[7..0], tx_data)
  end
end

if __FILE__ == $PROGRAM_NAME
  ref = RV::Uart.new('model')
  dut = PolledPort.new('circuit')
  state = {rst: 1, clk: 0, addr: UART, mem_read: 0, mem_write: 0,
           funct3: 4, rx_valid: 0, rx_data: 0, write_data: 0}
  [ref, dut].each { |part| edge(part, state.except(:clk)) }
  state[:rst] = 0
  256.times do |b|
    sequence = [
      [0, 0, 0, b, 1], [5, 1, 0, b ^ 255, 1],
      [0, 1, 0, b ^ 255, 1], [5, 1, 0, 0, 0], [0, 0, 1, 0, 0]
    ]
    sequence.each do |off, rd, wr, v, valid|
      state.merge!(addr: UART + off, mem_read: rd, mem_write: wr,
                   funct3: wr == 1 ? 0 : 4, rx_valid: valid, rx_data: v,
                   write_data: b)
      pair = [ref, dut].map do |part|
        drive(part, state)
        reply = part.get_output(:read_data)
        drive(part, clk: 1)
        [reply, *sample(part, :rx_accept, :tx_valid, :tx_data)]
      end
      raise pair.inspect unless pair[0] == pair[1]
      raise 'mapped' unless dut.get_output(:fault).zero?
    end
  end
  drive(dut, clk: 0, addr: UART + 8)
  raise 'alias' unless dut.get_output(:fault) == 1
  drive(dut, addr: UART, funct3: 2)
  raise 'width' unless dut.get_output(:fault) == 1
  puts '1280 device cycles matched, two invalid writes rejected'
end
