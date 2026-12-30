require 'circt/examples/gameboy'

GB = CIRCT::Examples::GameBoy

def wire_up(type, **pins)
  part = type.new
  part.cache_combinational_behavior!(static_expressions: true)
  drive(part, **pins)
  part
end

def drive(part, **pins)
  pins.each { |name, value| part.set_input(name, value) }
  part.propagate
end

def read(part, *pins)
  pins.map { |name| part.get_output(name) }
end

def edge(part, clock = :clk, **pins)
  drive(part, **pins, clock => 0)
  yield if block_given?
  drive(part, clock => 1)
end

if $PROGRAM_NAME == __FILE__
  divider = wire_up(GB::SpeedControl, reset: 1)
  edge(divider, :clk_sys)
  drive(divider, reset: 0)
  raise 'phase zero' unless read(divider, :ce, :ce_n, :ce_2x) == [1, 0, 1]
  puts 'Divider reset to phase zero'
end
