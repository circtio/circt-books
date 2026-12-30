require 'circt/examples/cpu8'

PROGRAM = [0x1a, 0x3b, 0x3c, 0x2d, 0xf0].freeze

def run_cpu(bytes, trace: false)
  raise 'three bytes' unless bytes.length == 3
  h = CIRCT::Examples::CPU8::Harness.new(memory_contents: PROGRAM)
  h.memory.load(bytes, 10)
  h.memory.write(13, 0x55)
  reads = []
  writes = []
  states = []
  sums = []
  32.times do |i|
    break if h.halted
    states << h.state
    addr = h.cpu.get_output(:mem_addr)
    rd = h.cpu.get_output(:mem_read_en)
    wr = h.cpu.get_output(:mem_write_en)
    reads << addr if rd == 1
    writes << [addr, h.cpu.get_output(:mem_data_out)] if wr == 1
    if trace
      printf "%2d %02X %04X %02X %04X %d%d ", i, h.state, h.pc, h.acc,
             addr, rd, wr
    end
    h.clock_cycle
    sums << h.acc if states.last == 6
    printf "%02X %d\n", h.acc, h.zero_flag ? 1 : 0 if trace
  end
  raise 'timeout' unless h.halted
  sequence = [0] + [1, 2, 5, 6] * 3 + [1, 2, 7, 1, 2]
  raise 'states' unless states == sequence && h.state == 0xff
  raise 'reads' unless reads == [0, 10, 1, 11, 2, 12, 3, 4]
  raise 'execute' unless sums == (1..3).map { |n| bytes.first(n).sum % 256 }
  raise 'halt' unless h.pc == 4
  expected = bytes.sum % 256
  raise 'write' unless writes == [[13, expected]]
  raise 'memory' unless h.memory.read(13) == expected
  raise 'acc' unless h.acc == expected
  raise 'zero' unless h.zero_flag == expected.zero?
  h
end

if $PROGRAM_NAME == __FILE__
  run_cpu([0xf8, 0x19, 0x19], trace: true)
end
