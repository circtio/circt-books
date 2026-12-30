require 'circt/examples/cpu8'

HD = CIRCT::HDL
Core = CIRCT::Examples::CPU8

def drive(component, **values)
  values.each { |name, v| component.set_input(name, v) }
  component.propagate
end

def read(component, *pins)
  pins.map { |name| component.get_output(name) }
end

def edge(component, **values)
  drive(component, **values, clk: 0)
  yield if block_given?
  drive(component, clk: 1)
end

def wire(component, name)
  component.internal_signals.fetch(name).get
end

if $PROGRAM_NAME == __FILE__
  chip = Core::CPU.new('processor')
  ins = chip.inputs.transform_values(&:width)
  outs = chip.outputs.transform_values(&:width)
  p ins, outs
  raise 'drivers' unless ins == {clk: 1, rst: 1, mem_data_in: 8}
  raise 'boundary' unless outs.length == 10 && outs[:mem_addr] == 16
  children = Core::CPU._instance_defs.to_h do |part|
    [part.fetch(:name), part.fetch(:component_class)]
  end
  puts children.keys.join(' ')
  raise 'unexpected revision' unless children.size == 14
  raise 'accumulator' unless children.fetch(:acc) == HD::Register
  raise 'controller' unless children.fetch(:ctrl) == Core::ControlUnit
end
