require_relative 'checksum'

class ClockedStore < HD::Component
  include CIRCT::DSL::Memory
  input :clk
  input :we
  input :addr, width: 16
  input :din, width: 8
  output :dout, width: 8
  memory :bytes, depth: 65_536, width: 8
  sync_write :bytes, clock: :clk, enable: :we, addr: :addr, data: :din
  sync_read :dout, from: :bytes, clock: :clk, addr: :addr

  def initialize_image(image)
    image.each_with_index { |b, i| mem_write(:bytes, i, b, 8) }
  end

  def cell(addr)
    mem_read(:bytes, addr)
  end
end

def replay(late)
  chip = Core::CPU.new('cpu').cache_combinational_behavior!
  mem = ClockedStore.new('synchronous')
  mem.initialize_image(checksum)
  edge(chip, rst: 1, mem_data_in: 0)
  drive(chip, rst: 0, clk: 0)
  rows = []
  64.times do
    rows << read(chip, *OBSERVE8, *BUS8)
    break if chip.get_output(:halted) == 1
    addr, rd, wr, byte = read(chip, *BUS8)
    old = mem.get_output(:dout)
    edge(mem, addr: addr, we: wr, din: byte) if (rd | wr) == 1
    reply = late ? old : mem.get_output(:dout)
    edge(chip, mem_data_in: reply)
    drive(chip, clk: 0)
  end
  [rows, mem.cell(0x0b2a)]
end

reference = Socket8.new(checksum).run(64)
bad, display = replay(true)
n = reference.each_index.find { |i| reference[i] != bad[i] }
p [n, reference[n], bad[n], display]
good, display = replay(false)
raise 'late undetected' unless n && bad != reference
raise 'timing' unless good == reference && display == 0x59
puts "#{good.size} samples match with the memory edge first"
