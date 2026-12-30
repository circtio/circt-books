require_relative 'echo'
require 'circt/sim/rust'
require 'circt/examples/riscv/hdl/ir_harness'

def wired_echo(byte, design = RV::CPU)
  native = CIRCT::Sim::Native::IR
  plan = native.compiled_plan(design.to_circt_design, backend: :compile,
                              optimize: false)
  core = native::Simulator.new(plan, backend: :compile)
  rom = RV::Memory.new('imem', size: 256)
  serial = RV::Uart.new('uart')
  rom.load_program(echo)
  core.reset
  core.poke('rst', 1)
  core.poke('clk', 0)
  core.evaluate
  core.poke('clk', 1)
  core.tick
  core.poke('clk', 0)
  core.poke('rst', 0)
  core.evaluate
  edge(serial, rst: 1)
  drive(serial, rst: 0)
  rx = nil
  sent = []
  trace = []
  14.times do |tick|
    pc = core.peek('inst_addr')
    drive(rom, addr: pc, mem_read: 1, funct3: RV::Funct3::WORD)
    core.poke('inst_data', rom.get_output(:read_data))
    core.evaluate
    names = %w[data_addr data_we data_re data_funct3 data_wdata]
    addr, wr, rd, size, data = names.map { |name| core.peek(name) }
    raise 'unmapped' if (wr | rd) == 1 && (addr & ~7) != UART
    rx = byte if tick == 3
    drive(serial, addr: addr, mem_read: rd, mem_write: wr, funct3: size,
                  write_data: data, rx_data: rx || 0, rx_valid: rx ? 1 : 0)
    core.poke('data_rdata', serial.get_output(:read_data))
    core.evaluate

    core.poke('clk', 1)
    core.tick
    drive(serial, clk: 1)
    rx = nil if serial.get_output(:rx_accept) == 1
    sent << serial.get_output(:tx_data) if serial.get_output(:tx_valid) == 1
    core.poke('clk', 0)
    core.evaluate
    drive(serial, clk: 0)
    trace << [pc, *%w[debug_x1 debug_x10 debug_x11].map { |n| core.peek(n) }]
  end
  trace.each { |r| puts format('%02x %02x %02x %08x', *r) } if byte == 65
  raise unless trace.map(&:first) == [0, 4, 8, 12, 4, 8, 12, 16,
                                      20, 24, 28, 32, 36, 4]
  raise unless sent == [byte] && rx.nil?
  raise unless trace[7][2] == byte && trace[13][1] == 0x60
  yield core if block_given?
ensure
  core&.close
end

if __FILE__ == $PROGRAM_NAME
  [65, 0, 255].each { |v| wired_echo(v) }
  puts '3 echoes passed'
end
