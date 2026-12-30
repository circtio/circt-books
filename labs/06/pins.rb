require 'circt/examples/riscv'

RV = CIRCT::Examples::RISCV
A = RV::Assembler

def drive(part, values)
  values.each { |name, value| part.set_input(name, value) }
  part.propagate
end

def sample(part, *ports)
  ports.map { |name| part.get_output(name) }
end

def edge(part, values = {})
  drive(part, values.merge(clk: 0))
  drive(part, clk: 1)
  drive(part, clk: 0)
end

if __FILE__ == $PROGRAM_NAME
  core = RV::CPU.new('rv')
  ins = core.inputs.transform_values(&:width)
  outs = core.outputs.transform_values(&:width)
  raise unless ins.fetch(:inst_data) == 32 && outs.fetch(:data_funct3) == 3
  puts "#{ins.size} input ports, #{outs.size} output ports"
  puts "#{ins.values.sum} bits in, #{outs.values.sum} bits out"
  puts "irq inputs #{ins.keys.grep(/^irq_/).join(' ')}"
end
