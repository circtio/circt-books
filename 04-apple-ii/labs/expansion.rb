require_relative 'socket'

class Expansion < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Sequential
  instance :host, Socket
  wire :reply, width: 8
  port :reply => [:host, :pd]
  Socket._port_defs.each do |pin|
    n = pin[:name]
    next if n == :pd
    if pin[:direction] == :in
      input n, width: pin[:width]
      port n => [:host, n]
    else
      output n, width: pin[:width]
      port [:host, n] => n
    end
  end

  sequential clock: :sample, reset_values: { reply: 0 } do
    data = mux(io_select[3], ram_addr[7..0], lit(0, width: 8))
    reply <= mux(device_select[3], lit(0xa5, width: 8), data)
  end

  def boot(code)
    cache_combinational_behavior!(static_expressions: true)
    @host.install(code)
    drive(self, clk_14m: 0, sample: 0, mem_clk: 0, flash_clk: 0, reset: 1,
          pause: 0, ps2_clk: 1, ps2_data: 1, gameport: 0)
  end

  def cell(addr)
    @host.cell(addr)
  end
end

if __FILE__ == $PROGRAM_NAME
  code = []
  [0xc3a7, 0xc0b1, 0xc4a7, 0xc0c1].each_with_index do |addr, i|
    code.concat([0xad, addr & 255, addr >> 8, 0x8d, i, 3])
  end
  code.concat([0x4c, code.size, 2])
  computer = Expansion.new('slot3')
  computer.boot(code)
  1.upto(600) do |tick|
    computer.set_input(:reset, 0) if tick == 15
    drive(computer, clk_14m: 0)
    pulse(computer, :sample)
    drive(computer, clk_14m: 1)
    pulse(computer, :mem_clk)
  end
  results = 4.times.map { |i| computer.cell(0x0300 + i) }
  puts results.map { |v| '%02X' % v }.join(' ')
  raise 'slot' unless results == [0xa7, 0xa5, 0, 0]
end
