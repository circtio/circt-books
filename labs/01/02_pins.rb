require 'circt/components'

H = CIRCT::HDL

def drive(part, **values)
  values.each do |name, value|
    width = part.inputs.fetch(name).width
    raise "bad #{name}=#{value}" unless (0...(1 << width)).cover?(value)
    part.set_input(name, value)
  end
  part.propagate
end

def read(part, *pins)
  pins.map { |name| part.outputs.fetch(name).get }
end

def check(part, **expected)
  actual = read(part, *expected.keys)
  return if actual == expected.values

  raise "#{part.name} expected #{expected}, got #{actual}"
end

if $PROGRAM_NAME == __FILE__
  inv = H::NotGate.new('inv')
  [0, 1].each do |a|
    drive(inv, a: a)
    check(inv, y: 1 - a)
  end
  puts 'Inverter checked'
end
