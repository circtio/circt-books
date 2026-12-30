require_relative 'frame'

def follow(image, index)
  launch(image) do |s|
    t = 0
    while ram_bytes(s, FRAME + index - 1, 1) == [0]
      raise 'previous character' if t >= 500_000
      s.runner_run_cycles(64)
      t += 64
    end
    history, reads, sums = [], [], []
    10_000.times do
      pc = s.peek('pc_out')
      state = s.peek('state_out')
      addr = s.peek('mem_addr')
      if state == 1 && pc == 0x46c
        count, *z = ram_bytes(s, 0x46, 5)
        pair = z.last(2).map { |byte| signed8(byte) }
        history << [count, *pair]
        puts "#{t} loop #{history.last.inspect}"
      end
      if history.size >= 4 && state == 0x0d
        byte = ram_bytes(s, addr, 1).first
        reads << [addr, byte]
        puts '%d read %04X -> %02X' % [t, addr, byte]
      end
      if s.peek('mem_write_en') == 1
        byte = s.peek('mem_data_out')
        sums << byte if addr == 0x4f
        if addr == FRAME + index
          puts '%d write %04X <- %02X' % [t, addr, byte]
          raise 'character' unless byte == '#'.ord
          return [history, reads, sums]
        end
      end
      s.runner_run_cycles(1)
      t += 1
    end
    raise 'no output'
  end
end

first = [[0, 0, 0], [1, -5, -4], [2, -3, 6], [3, -11, -13]]
probes = [[0x10b, 2], [0x10d, 2], [0x122, 1], [0x111, 1]]
original = [first + [[4, -17, 3]], probes, [0, 41, 45, 34]]
raise 'first path' unless follow(assembled, 97) == original

patched = assembled
(9..15).each { |n| patched[0x100 + n] = 1 }
shorter = [first, [[0x10b, 1]], [0, 41, 45]]
raise 'early exit' unless follow(patched, 97) == shorter
