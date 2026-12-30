require_relative '23_cpu'
require_relative '08_fast'
require_relative '24_program'

class Ram < CIRCT::Component
  include CIRCT::DSL::Memory
  input :clk
  input :we
  input :addr, width: 15
  input :din, width: 8
  output :dout, width: 8
  memory :bytes, depth: 32_768, width: 8
  sync_write :bytes, clock: :clk, enable: :we, addr: :addr, data: :din
  async_read :dout, from: :bytes, addr: :addr
end

class Rom < CIRCT::Component
  include CIRCT::DSL::Memory
  input :addr, width: 13
  output :dout, width: 8
  memory :bytes, depth: 8192, width: 8,
                 initial: fill(assemble(CLOCK))[0xe000, 8192]
  async_read :dout, from: :bytes, addr: :addr
end

# Counts a thousand clock cycles, over and over, and asks for the
# processor each time. It goes on asking until it's told "seen".
class Timer < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :seen
  output :irq_n
  wire :left, width: 10
  wire :asking

  behavior { irq_n <= ~asking }

  sequential clock: :clk, reset: :rst, reset_values: {left: 999, asking: 0} do
    finished = left == 0
    left <= mux(finished, lit(999, width: 10), left - 1)
    asking <= finished | (asking & ~seen)
  end
end

class Computer < CIRCT::Component
  input :clk
  input :rst
  input :button_n
  output :fresh
  output :letter, width: 8
  wire :addr, width: 16
  wire :to_cpu, width: 8
  wire :from_cpu, width: 8
  wire :from_ram, width: 8
  wire :from_rom, width: 8
  wire :rw
  wire :irq_n
  wire :seen
  wire :ram_we
  wire :one

  instance :cpu, CPU6502
  instance :ram, Ram
  instance :rom, Rom
  instance :timer, Timer
  port :clk => [[:cpu, :clk], [:ram, :clk], [:timer, :clk]]
  port :rst => [[:cpu, :rst], [:timer, :rst]]
  port :one => [[:cpu, :enable], [:cpu, :ready]]
  port :button_n => [:cpu, :nmi_n]
  port [:cpu, :addr] => :addr
  port [:cpu, :data_out] => :from_cpu
  port [:cpu, :rw] => :rw
  port :to_cpu => [:cpu, :data_in]
  port :ram_we => [:ram, :we]
  port :from_cpu => [:ram, :din]
  port [:ram, :dout] => :from_ram
  port [:rom, :dout] => :from_rom
  port :seen => [:timer, :seen]
  port [:timer, :irq_n] => :irq_n
  port :irq_n => [:cpu, :irq_n]
  wire :ram_addr, width: 15
  wire :rom_addr, width: 13
  port :ram_addr => [:ram, :addr]
  port :rom_addr => [:rom, :addr]

  behavior do
    one <= 1
    ram_addr <= addr[14..0]
    rom_addr <= addr[12..0]
    in_ram = ~addr[15]
    in_rom = addr[15..13] == 7
    ram_we <= in_ram & ~rw
    to_cpu <= mux(in_ram, from_ram, mux(in_rom, from_rom, lit(0, width: 8)))
    fresh <= (addr == 0xd000) & ~rw
    letter <= from_cpu
    seen <= (addr == 0xd010) & ~rw
  end
end

if $PROGRAM_NAME == __FILE__
  with_simulator(Computer) do |s|
    s.poke(:button_n, 1).poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate
    page = ''
    6_500.times do
      page << s.peek(:letter).chr if s.peek(:fresh) == 1
      s.step(:clk).evaluate
    end
    puts page
    raise 'wrong time' unless page.start_with?('00:58 00:59 01:00')
  end
end
