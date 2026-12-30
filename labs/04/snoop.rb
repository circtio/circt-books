require_relative 'echo'
require_relative 'serial'

events = scans(0x1c, 0x32)
lab = AppleBench.new(ECHO)
puts 'tick   lo  ext  cpu DI WE  D PC   OP  A  X  P  K ack'
1.upto(1510) do |tick|
  b = lab.board
  send_pins(b, events, tick)
  lab.cycle
  data = [lab.low_address, b.get_output(:ram_addr),
          probe(b, :cpu_addr), probe(b, :cpu_din),
          *outs(b, :ram_we, :d, :pc_debug, :opcode_debug,
                :a_debug, :x_debug, :p_debug),
          probe(b, :k), b.get_output(:read_key)]
  fmt = '%4d %04X %04X %04X %02X %2d %02X %04X %02X %02X %02X %02X %02X %3d'
  puts format(fmt, tick, *data)
  raise 'write' if tick == 564 && data[1, 5] != [0x0427, 0x0427, 0, 1, 0xc1]
end
raise 'text' unless lab.memory.values_at(0x0427, 0x0400) == [0xc1, 0xc2]
