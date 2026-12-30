require_relative 'board'
require 'circt/examples/apple2'
AppleCPU = CIRCT::Examples::Apple2::CPU6502

def run_apple(bytes)
  c = AppleCPU.new('apple')
  ram = Array.new(65_536, 0)
  ram[0xfffc, 2] = [0, 0x80]
  ram[START, bytes.size] = bytes
  ram[DATA_BASE, VALUES.size] = VALUES
  edge(c, reset: 1, enable: 1, nmi_n: 1, irq_n: 1, so_n: 1, di: 0)
  drive(c, reset: 0)
  writes = []
  150.times do |k|
    a, we, data = sample(c, :addr, :we, :do_out)
    if we == 1
      ram[a] = data
      writes << [k, a, data]
      break if a == 0x40
    end
    edge(c, di: ram[a])
  end
  p writes
  p sample(c, :debug_pc, :debug_a, :debug_x)
  writes
end
writes = run_apple(IMAGE)
raise unless writes == [[5, 509, 128], [6, 508, 2], [59, 64, 42]]
probe = [0xa9, 42, 0x85, 0x40, 0x4c, 4, 0x80]
raise unless run_apple(probe) == [[6, 64, 42]]
