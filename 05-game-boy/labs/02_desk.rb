require_relative '02_panel'
require_relative '../../04-apple-ii/labs/03_desk'

# Put a machine and a panel on one table, as in Volume 4.
def with_panel(type)
  name = "#{type.name}WithPanel"
  return Object.const_get(name) if Object.const_defined?(name)

  ins = type._ports.select { |port| port.direction == :in }
  setup = Class.new(CIRCT::Component) do
    ins.each { |port| input port.name, width: port.width }
    input :data_in, width: 8
    output :addr, width: 16
    output :data_out, width: 8
    output :rw
    wire :write
    wire :place, width: 13
    instance :machine, type
    instance :panel, Panel
    ins.each { |port| port port.name => [:machine, port.name] }
    port :clk => [:panel, :clk]
    port :rst => [:panel, :rst]
    {dot: 2, shift: 1, latch: 1, top: 1}.each do |wire_name, width|
      wire wire_name, width: width
      port [:machine, wire_name] => wire_name
      port wire_name => [:panel, wire_name]
    end
    port [:panel, :write] => :write
    port [:panel, :place] => :place
    port [:panel, :byte] => :data_out
    behavior do
      addr <= cat(lit(0, width: 3), place)
      rw <= ~write
    end
  end
  Object.const_set(name, setup)
end

# Four shades, from light to dark, in red, green and blue
SHADES = [[224, 232, 200], [152, 176, 112], [72, 104, 72], [24, 32, 32]]

class Pocket < Desk
  PICTURE = 154 * 456

  def initialize(type, memories = {}, pins = {})
    @plan = SIMULATORS.compiled_plan(with_panel(type).to_circt_design,
                                     backend: :jit)
    switch_on(memories, pins)
  end

  def pictures(n) = run(n * PICTURE)

  # What's on the glass: 144 rows of 160 numbers from 0 to 3
  def rows
    bytes = @s.runner_read_memory(0, 5760, mapped: false)
    bytes.each_slice(40).map do |row|
      row.flat_map { |byte| [byte >> 6, byte >> 4 & 3, byte >> 2 & 3, byte & 3] }
    end
  end

  # Save the glass as a picture, with every dot three times as large
  def save(name)
    Dir.mkdir('pictures') unless Dir.exist?('pictures')
    lines = rows.flat_map do |row|
      [row.flat_map { |dot| SHADES[dot] * 3 }.pack('C*')] * 3
    end
    write_png("pictures/#{name}.png", 480, lines)
    puts "saved pictures/#{name}.png"
  end
end
