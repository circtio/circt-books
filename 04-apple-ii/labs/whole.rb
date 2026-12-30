require_relative 'socket'
require_relative 'transactions'

events = scans(0x1c, 0x32)
lab, expected, acks, = transactions(ECHO, events, 1510)
socket = Socket.new('complete')
socket.start(ECHO)
old_we = old_read = 0
writes, clears = [], []
raw, prior = [], 0
1.upto(1510) do |tick|
  send_pins(socket, events, tick)
  socket.cycle(tick) do |host|
    now = host.get_output(:read_key)
    raw << tick if now == 1 && prior == 0
    prior = now
  end
  a, we, d, read = outs(socket, :ram_addr, :ram_we, :d, :read_key)
  if we == 1
    writes << [tick, a, d, 0] if old_we == 0
    raise 'bus changed' unless writes.last[1, 2] == [a, d]
    writes.last[3] += 1
  end
  clears << tick if read == 1 && old_read == 0
  old_we, old_read = we, read
end
p writes, clears, raw, acks
raise 'writes' unless writes == expected
raise "sampling phase" unless raw == acks
raise "ack timing" unless clears == acks.map { |t| t - 1 }
raise 'cells' unless [socket.cell(0x427), socket.cell(0x400)] == [0xc1, 0xc2]
(0...0xc000).each do |addr|
  raise format('RAM %04X', addr) unless socket.cell(addr) == lab.memory.fetch(addr)
end
ports = %i[pc_debug opcode_debug a_debug x_debug y_debug s_debug p_debug]
p outs(socket, *ports), outs(lab.board, *ports)
raise 'CPU' unless outs(socket, *ports) == outs(lab.board, *ports)
puts "Matched all 49152 RAM bytes and #{ports.size} CPU outputs"
