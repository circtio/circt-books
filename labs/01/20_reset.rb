require_relative '10_clock'
require 'circt/sim/rust'
require 'tmpdir'

[H::DFlipFlop, H::DFlipFlopAsync, H::Register, SynchronousBit].each do |type|
  design = CIRCT.compile(type, frontend: :ruby)
  rtl = CIRCT::Codegen.verilog(design)
  puts type.name.split('::').last
  sensitivity = rtl.lines.find { |line| line.include?('posedge clk') }
  raise 'clock' unless sensitivity
  async = type != SynchronousBit
  raise 'reset sensitivity' unless sensitivity.include?('posedge rst') == async
  puts sensitivity.strip
  Dir.mktmpdir do |dir|
    CIRCT::Session.open(design, backend: :interpreter, cache: dir) do |s|
      s.poke(:rst, 1).poke(:en, 1).poke(:d, 1)
      s.step(:clk)
      s.expect(:q, 0)
      s.poke(:rst, 0)
      s.step(:clk)
      s.expect(:q, 1)
      s.poke(:clk, 0).evaluate
      s.poke(:rst, 1).evaluate
      low = s.peek(:q)
      s.expect(:q, async ? 0 : 1)
      s.poke(:clk, 1).commit
      s.expect(:q, 0)
      puts "low phase #{low} rising 0"
    end
  end
end
