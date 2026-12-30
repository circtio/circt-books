require_relative 'board'
require 'circt/sim/rust'
require 'tmpdir'
image = [0xa9, 0x2a, 0x8d, 0, 4, 0x4c, 5, 2]
ref = AppleBench.new(image)
mem = ref.memory.dup
design = CIRCT.compile(Apple::Apple2, frontend: :ruby)
Dir.mktmpdir do |dir|
  CIRCT::Session.open(design, backend: :interpreter, cache: dir) do |s|
    {pause: 0, pd: 0, gameport: 0, ps2_clk: 1, ps2_data: 1, flash_clk: 0,
     ram_do: 0, reset: 1, clk_14m: 0}.each { |n, v| s.poke(n, v) }
    s.evaluate
    writes = []
    first = nil
    ref.run(180) do |n, rb|
      s.poke(:reset, 0) if n == 15
      s.poke(:clk_14m, 0).evaluate
      low = s.peek(:ram_addr)
      raise 'low phase' if n == 1 && ref.low_address != low
      s.poke(:ram_do, mem.fetch(low)).evaluate
      s.poke(:clk_14m, 1).commit
      s.expect(:ram_we, rb.get_output(:ram_we))
      a = rb.get_output(:ram_addr)
      first ||= [n, a, s.peek(:ram_addr)] if a != s.peek(:ram_addr)
      addr = s.peek(:ram_addr)
      if s.peek(:ram_we) == 1 && addr < 0xc000
        s.expect(:ram_addr, a).expect(:d, rb.get_output(:d))
        mem[addr] = s.peek(:d)
        writes << n
      end
    end
    p first
    raise 'first' unless first == [1, 0x17e0, 0x1468]
    raise 'memory' unless mem == ref.memory && mem[0x400] == 42
    puts "#{s.cycle} ticks, writes at #{writes.join(' ')}"
  end
end

def starting_pair(type, dir)
  obj = type.new('timing')
  drive(obj, clk_14m: 0, text_mode: 1, page2: 0, hires: 0)
  pulse(obj)
  design = CIRCT.compile(type, frontend: :ruby)
  CIRCT::Session.open(design, backend: :interpreter, cache: dir) do |s|
    s.poke(:text_mode, 1).poke(:page2, 0).poke(:hires, 0)
    s.step(:clk_14m)
    [obj.get_output(:video_address), s.peek(:video_address)]
  end
end

Dir.mktmpdir do |dir|
  original = starting_pair(Apple::TimingGenerator, dir)
  path = 'examples/apple2/hdl/timing_generator.rb'
  src = File.read(path)
  src.sub!('class TimingGenerator ', 'class SeededTiming ') or raise 'class'
  src.sub!('sequential clock: :clk_14m,',
           'sequential clock: :clk_14m, initial_values: {v: 0xfa},') or raise 'seed'
  file = File.join(dir, 'seeded_timing.rb')
  File.write(file, src)
  require file
  fixed = starting_pair(Apple::SeededTiming, dir)
  p original, fixed
  raise 'baseline' unless original == [0x17e0, 0x1468]
  raise 'address' unless fixed == [0x17e0, 0x17e0]
end
