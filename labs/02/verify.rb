require 'circt/examples/cpu8'
require 'circt/sim/rust'
require 'tmpdir'
family = CIRCT::Examples::CPU8
image = [0xa0, 0x2a, 0x2d, 0xf0]
ref = family::Harness.new(memory_contents: image)
design = CIRCT.compile(family::CPU, frontend: :ruby)
pins = %i[pc_out state_out mem_addr mem_read_en mem_write_en mem_data_out
          acc_out halted]
Dir.mktmpdir do |dir|
  built = CIRCT::Backends.default.build(design, backend: :interpreter,
                                       cache: dir, debug: true)
  model = CIRCT::Model.load(File.dirname(built.path))
  ram = family::Memory64K.new
  ram.load(image)
  CIRCT::Session.open(model) do |s|
    s.reset(:rst, clock: :clk)
    24.times do |i|
      s.poke(:clk, 0).evaluate
      pins.each { |pin| s.expect(pin, ref.cpu.get_output(pin)) }
      break if s.peek(:halted) == 1
      addr = s.peek(:mem_addr)
      if s.peek(:mem_write_en) == 1
        ram.write(addr, s.peek(:mem_data_out))
      end
      s.poke(:mem_data_in, ram.read(addr)).step(:clk)
      ref.clock_cycle
    end
    raise 'halt' unless ref.halted && s.peek(:halted) == 1
    raise 'memory' unless (0...65536).all? { |a| ram.read(a) == ref.memory.read(a) }
    puts "#{s.cycle} commits, RAM[13] = #{ram.read(13)}"
  end
end
