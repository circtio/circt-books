require_relative '12_cpu'
require 'circt/sim/rust'
require 'tmpdir'

def with_simulator(type)
  design = CIRCT.compile(type, frontend: :ruby)
  Dir.mktmpdir do |dir|
    CIRCT::Session.open(design, backend: :jit, cache: dir) { |s| yield s }
  end
end

# Like run in 05_bench.rb, but for the second simulator. It gives up
# quietly at the limit, since a random program may never stop.
def quick(s, memory, limit)
  s.poke(:rst, 1).step(:clk)
  s.poke(:rst, 0).evaluate
  log = []
  limit.times do
    break if s.peek(:halted) == 1

    row = [s.peek(:state_out), '-', 0, 0]
    address = s.peek(:mem_addr)
    if s.peek(:mem_read_en) == 1
      s.poke(:mem_data_in, memory[address])
      row = [row[0], 'R', address, memory[address]]
    elsif s.peek(:mem_write_en) == 1
      row = [row[0], 'W', address, s.peek(:mem_data_out)]
    end
    log << row + [s.peek(:acc_out), s.peek(:zero_flag_out)]
    s.step(:clk)
    s.evaluate
    memory[address] = row[3] if row[1] == 'W'
  end
  log
end

def difference(ours, theirs, memory, limit)
  copy = memory.dup
  a = quick(ours, memory, limit)
  b = quick(theirs, copy, limit)
  return nil if a == b && memory == copy

  i = (0...limit).find { |n| a[n] != b[n] }
  "cycle #{i}: ours #{a[i]}, CPU8 #{b[i]}"
end
