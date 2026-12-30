require 'circt/examples/apple2'
Apple = CIRCT::Examples::Apple2

def drive(part, **pins)
  pins.each { |name, value| part.set_input(name, value) }
  part.propagate
end

def pulse(part, clock = :clk_14m)
  [0, 1].each { |level| drive(part, clock => level) }
end

def probe(part, name)
  part.internal_signals.fetch(name).get
end

def outs(part, *names)
  names.map { |name| part.get_output(name) }
end

if __FILE__ == $PROGRAM_NAME
  board = Apple::Apple2.new('socket')
  puts "#{board.inputs.size} inputs, #{board.outputs.size} outputs"
  raise 'address width' unless board.outputs.fetch(:ram_addr).width == 16
  raise 'return width' unless board.inputs.fetch(:ram_do).width == 8
  children = Apple::Apple2._instance_defs
  children.each do |child|
    puts "#{child[:name]} = #{child[:component_class].name.split('::').last}"
  end
  cpu = children.find { |c| c[:name] == :cpu }
  raise 'CPU type' unless cpu[:component_class] == Apple::CPU6502
  raise 'CPU clock' unless cpu[:connections][:clk] == :q3
  raise 'return path' unless cpu[:connections][:di] == :cpu_din
end
