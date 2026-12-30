require 'circt/components'
require 'circt/sim/rust'
require 'circt/test'
require 'tmpdir'

adder = CIRCT::HDL::FullAdder
rows = [0, 1].repeated_permutation(3).map do |a, b, c|
  total = a + b + c
  {inputs: {a: a, b: b, cin: c}, outputs: {sum: total & 1, cout: total >> 1}}
end
reference = CIRCT::Test.check(adder.new('ref'), rows)
design = CIRCT.compile(adder, frontend: :ruby, top: 'AdderBit')
raise 'top' unless design.top_name == 'AdderBit'
Dir.mktmpdir do |folder|
  CIRCT::Session.open(design, backend: :interpreter, cache: folder) do |sim|
    actual = CIRCT::Test.check(sim, rows)
    raise 'disagreement' unless actual == reference
    puts "#{actual.size} vectors matched on #{sim.backend}"
  end
end
rtl = CIRCT::Codegen.verilog(design)
raise 'module' unless rtl.match?(/\bmodule\s+AdderBit\b/)
puts 'AdderBit module present'
File.open('AdderBit.sv', 'wx') { |file| file.write(rtl) } if ENV['EXPORT_RTL'] == '1'
