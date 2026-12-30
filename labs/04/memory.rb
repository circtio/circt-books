require_relative 'pins'

class MemoryCard < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Memory
  input :clk
  input :we
  input :addr, width: 16
  input :d, width: 8
  output :ram_do, width: 8
  wire :select_ram
  wire :ram_byte, width: 8

  instance :ram, Apple::RAM
  port :clk => [:ram, :clk]
  port :we => [:ram, :we]
  port :select_ram => [:ram, :cs]
  port :addr => [:ram, :addr]
  port :d => [:ram, :din]
  port [:ram, :dout] => :ram_byte
  memory :rom, depth: 0x3000, width: 8, readonly: true

  behavior do
    is_ram = ~(addr[15] & addr[14])
    is_rom = addr >= lit(0xd000, width: 16)
    select_ram <= is_ram
    index = cat(addr[13] & addr[12], ~addr[12], addr[11..0])
    safe = mux(is_rom, index, lit(0, width: 14))
    byte = mem_read_expr(:rom, safe, width: 8)
    ram_do <= mux(is_ram, ram_byte, mux(is_rom, byte, lit(0, width: 8)))
  end

  def load(bytes, addr)
    @ram.load_binary(bytes, addr)
  end

  def cell(addr)
    @ram.read_mem(addr)
  end

  def set_vector(addr)
    mem_write(:rom, 0x2ffc, addr & 255, 8)
    mem_write(:rom, 0x2ffd, addr >> 8, 8)
  end
end

if __FILE__ == $PROGRAM_NAME
  card = MemoryCard.new('dram')
  card.set_vector(0x0213)
  [0x0000, 0xbfff, 0xc000, 0xfffc].each do |addr|
    drive(card, clk: 0, we: 1, d: 0x73, addr: addr)
    drive(card, clk: 1)
  end
  bytes = [0x0000, 0xbfff, 0xc000, 0xfffc, 0xfffd].map do |addr|
    drive(card, clk: 0, we: 0, addr: addr)
    card.get_output(:ram_do)
  end
  puts bytes.map { |x| '%02X' % x }.join(' ')
  raise 'memory boundary' unless bytes == [0x73, 0x73, 0, 0x13, 2]
end
