require_relative 'echo'
require_relative 'serial'

def transactions(code, events, ticks)
  lab = AppleBench.new(code)
  writes, clears, keys = [], [], []
  we_was = clear_was = key_was = 0
  1.upto(ticks) do |t|
    b = lab.board
    send_pins(b, events, t)
    lab.cycle
    addr, we, data, clear = outs(b, :ram_addr, :ram_we, :d, :read_key)
    key = probe(b, :k)
    if we == 1
      if we_was.zero?
        writes << [t, addr, data, 0]
      end
      raise 'unstable write' unless writes.last[1, 2] == [addr, data]
      writes.last[3] += 1
    end
    clears << t if clear == 1 && clear_was.zero?
    keys << [t, key] if key != key_was
    we_was, clear_was, key_was = we, clear, key
  end
  [lab, writes, clears, keys]
end

if __FILE__ == $PROGRAM_NAME
  lab, writes, clears, keys = transactions(ECHO, scans(0x1c, 0x32), 1510)
  p writes, clears, keys
  raise 'stores' unless writes == [[564, 0x0427, 0xc1, 5], [1419, 0x0400, 0xc2, 5]]
  raise 'acks' unless clears == [613, 1468]
  raise 'text' unless lab.memory.values_at(0x0427, 0x0400) == [0xc1, 0xc2]
end
