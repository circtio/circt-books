require_relative '03_television'
require 'circt/sim/rust'
require 'rhdl/codegen'
require 'rhdl/sim/native/ir/simulator'
require 'zlib'

SIMULATORS = CIRCT::Sim::Native::IR

# Put a machine and a television on one table. The television's notebook
# is the memory that the second simulator keeps for processors. To get at
# it, a design needs pins with the names addr, data_out, data_in and rw.
def with_television(type)
  name = "#{type.name}WithTelevision"
  return Object.const_get(name) if Object.const_defined?(name)

  ins = type._ports.select { |port| port.direction == :in }
  setup = Class.new(CIRCT::Component) do
    ins.each { |port| input port.name, width: port.width }
    input :data_in, width: 8
    output :addr, width: 16
    output :data_out, width: 8
    output :rw
    output :color
    wire :video
    wire :sync
    wire :write
    wire :place, width: 15
    instance :machine, type
    instance :tv, Television
    ins.each { |port| port port.name => [:machine, port.name] }
    port :clk => [:tv, :clk]
    port :rst => [:tv, :rst]
    port [:machine, :video] => :video
    port [:machine, :sync] => :sync
    port :video => [:tv, :video]
    port :sync => [:tv, :sync]
    port [:tv, :write] => :write
    port [:tv, :place] => :place
    port [:tv, :byte] => :data_out
    port [:tv, :color] => :color
    behavior do
      addr <= place
      rw <= ~write
    end
  end
  Object.const_set(name, setup)
end

class Desk
  def initialize(type, memories = {}, pins = {})
    @plan = SIMULATORS.compiled_plan(with_television(type).to_circt_design,
                                     backend: :jit)
    switch_on(memories, pins)
  end

  # Start again, with other things in the memories
  def switch_on(memories = {}, pins = {})
    @s.close if @s
    @s = SIMULATORS::Simulator.new(@plan, backend: :jit)
    memories.each { |name, bytes| load(name, bytes) }
    pins.each { |name, value| set(name, value) }
    set(:rst, 1)
    run(1)
    set(:rst, 0)
    self
  end

  def load(name, bytes, at: 0)
    @s.write_memory("machine__#{name}", bytes, offset: at)
  end

  def set(pin, value) = @s.poke(pin.to_s, value)
  def look(name) = @s.peek("machine__#{name}")
  def run(ticks) = @s.runner_run_cycles(ticks)

  def pictures(n) = run(n * 262 * 14 * 65)

  # What the television has in its notebook: 192 rows of 560 dots
  def rows
    bytes = @s.runner_read_memory(0, 70 * 192, mapped: false)
    bytes.each_slice(70).map do |row|
      row.flat_map { |byte| 8.times.map { |i| byte[i] } }
    end
  end

  # Save the screen as a picture that you can look at. Each row is drawn
  # twice, because the rows of a television are two dots apart.
  def save(name)
    Dir.mkdir('pictures') unless Dir.exist?('pictures')
    lines = rows.flat_map { |row| [paint(row).pack('C*')] * 2 }
    write_png("pictures/#{name}.png", 560, lines)
    puts "saved pictures/#{name}.png"
  end

  # Red, green and blue for each dot in a row
  def paint(row) = row.flat_map { |dot| [dot * 255] * 3 }
end

def write_png(path, width, lines)
  part = lambda do |name, bytes|
    [bytes.length].pack('N') + name + bytes +
      [Zlib.crc32(name + bytes)].pack('N')
  end
  size = [width, lines.length, 8, 2, 0, 0, 0].pack('NNCCCCC')
  dots = Zlib.deflate(lines.map { |line| "\0".b + line }.join)
  File.binwrite(path, "\x89PNG\r\n\x1A\n".b + part.('IHDR', size) +
                      part.('IDAT', dots) + part.('IEND', ''.b))
end
