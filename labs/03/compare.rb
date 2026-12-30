require_relative 'trace'
require_relative 'native_bus'

PREFIX = [0xa2, 2, 0xa0, 3, 0xa9, 0x81, 0x38].freeze
FILL = {0x40 => 0xfe, 0x41 => 2, 0x42 => 1, 0x43 => 3, 0x301 => 0x21,
        0x340 => 0x80, 0x341 => 2, 0x342 => 0x81, 0x343 => 0x22,
        0x1fe => 0x34, 0x1ff => 0x81, 0x100 => 0x82, 0x1fd => 0,
        0xfffe => 0x34, 0xffff => 0x81}.freeze

compiled(MOS::CPU) do |sim|
  fast = CompiledBus.new(sim)
  b = boot([])
  clocks = 0
  Dec.build_decode_data.keys.sort.each do |opcode|
    bytes = PREFIX + [opcode, 0x40, 3, 0xea]
    fast.start(bytes) { |m| FILL.each { |k, v| m[k] = v } }
    b.mem.load_program(bytes, START)
    FILL.each { |k, v| b.mem.write(k, v) }
    reset(b)
    6.times { edge(b) }
    reached = false
    changed = []
    25.times do |n|
      left = snapshot(b)
      right = snapshot(fast)
      raise [opcode, n, left, right].inspect unless left == right
      addr = left[:addr]
      if left[:rw] == 1
        raise 'read' unless b.get_output(:reply) == fast.mem.fetch(addr)
      else
        changed << addr
      end
      if n > 15 && (left[:sync] == 1 || left[:halted] == 1)
        reached = true
        break
      end
      if n == 15
        raise unless left.values_at(:sync, :reg_pc) == [1, START + PREFIX.size]
      end
      edge(b)
      fast.tick
      clocks += 1
    end
    raise opcode.to_s(16) unless reached
    changed.uniq.each do |a|
      raise 'memory' unless b.mem.read(a) == fast.mem.fetch(a)
      b.mem.write(a, 0)
    end
  end
  raise 'cycle count' unless clocks == 3047
  puts "151 instruction cases, #{clocks} compared clocks"
end
