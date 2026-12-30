require_relative '14_copy'
require 'circt/sim/rust'
require 'tmpdir'

def pattern(n)
  (n * 73 + (n >> 8) * 17 + 41) & 255
end

design = CIRCT.compile(CopyBench, frontend: :ruby)
Dir.mktmpdir do |root|
  CIRCT::Session.open(design, backend: :interpreter, cache: root) do |s|
    s.poke(:clk, 0).poke(:probe_clk, 0).poke(:reset, 1).step(:clk)
    s.poke(:reset, 0).poke(:load, 1)
    2048.times do |i|
      s.poke(:slot, 0x120 + i).poke(:value, pattern(i)).step(:probe_clk)
    end
    s.poke(:load, 0).poke(:ce, 1).poke(:wr, 1).poke(:lcd_mode, 3)
    [0xc1, 0x23, 4, 0x56, 0x7f].each_with_index do |v, i|
      s.poke(:addr, i + 1).poke(:din, v).step(:clk)
    end
    s.poke(:wr, 0)
    2048.times do |i|
      s.poke(:clk, 0).evaluate
      s.expect(:source, 0xc120 + i).expect(:target, 0x8450 + i)
      s.expect(:status, 127 - i / 16).expect(:request, 1)
      s.poke(:clk, 1).commit
      s.poke(:clk, 0).evaluate
      s.expect(:store, 1).expect(:reply, pattern(i))
      s.poke(:clk, 1).commit
    end
    s.poke(:clk, 0).evaluate
    s.expect(:status, 255).expect(:store, 0).expect(:request, 0)
    2048.times do |i|
      s.poke(:slot, 0x450 + i).step(:probe_clk)
      s.expect(:observed, pattern(i))
    end
    puts '128 blocks, final destination 8C4F, 2048 bytes checked'
  end
end
