require 'circt/examples/mos6502'

MOS = CIRCT::Examples::MOS6502
CU = MOS::ControlUnit
Dec = MOS::InstructionDecoder

def drive(part, values)
  values.each { |pin, value| part.set_input(pin, value) }
  part.propagate
end

def sample(part, *pins)
  pins.map { |pin| part.get_output(pin) }
end

def edge(part, values = {})
  drive(part, values.merge(clk: 0))
  yield if block_given?
  drive(part, clk: 1)
  drive(part, clk: 0)
end

def reset(part, values = {})
  edge(part, values.merge(rst: 1))
  drive(part, rst: 0)
end

if __FILE__ == $PROGRAM_NAME
  cpu = MOS::CPU.new('mos')
  ins = cpu.inputs.transform_values(&:width)
  outs = cpu.outputs.transform_values(&:width)
  raise unless ins.fetch(:data_in) == 8 && outs.fetch(:addr) == 16
  raise unless ins.size == 16 && outs.size == 14
  puts "#{ins.size} inputs and #{outs.size} outputs"
  parts = MOS::CPU._instance_defs
  raise unless parts.size == 13
  parts.each do |d|
    puts "#{d[:name]} #{d[:component_class].name.split('::').last}"
  end
  wires = MOS::CPU._connection_defs
  raise unless wires.any? { |w| w[:source] == :rdy }
  puts "#{wires.length} port mappings before fan-out"
end
