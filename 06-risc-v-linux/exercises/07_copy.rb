require_relative '../labs/04_model'
require_relative '../labs/07_table'
require_relative '../labs/08_cpu'

# a0: to, a1: from, a2: how many bytes
COPY = <<~END
  COPY:   or   t0, a0, a1
          andi t0, t0, 3
          bnez t0, BYTES         # not aligned
  WORDS:  sltiu t0, a2, 4
          bnez t0, BYTES         # fewer than four are left
          lw   t1, 0(a1)
          sw   t1, 0(a0)
          addi a0, a0, 4
          addi a1, a1, 4
          addi a2, a2, -4
          j    WORDS
  BYTES:  beqz a2, OUT
          lbu  t1, 0(a1)
          sb   t1, 0(a0)
          addi a0, a0, 1
          addi a1, a1, 1
          addi a2, a2, -1
          j    BYTES
  OUT:    ret
END

def copy(entry, from, to, length)
  bytes, names = assemble(<<~END)
          li   a0, #{to}
          li   a1, #{from}
          li   a2, #{length}
          call #{entry}
  DONE:   j    DONE
  #{COPY}
  END
  text = Random.new(7).bytes(1024).bytes
  bench = Bench.new(Cpu, bytes + [0] * (0x1000 - bytes.length) + text)
  bench.step until bench.look(:done_pc) == names['DONE']
  here = (length + 8).times.map { |i| (bench.word((to + i) & ~3) >> 8 * ((to + i) & 3)) & 255 }
  raise 'wrong' if here != text[from - 0x1000, length] + [0] * 8

  bench.ticks
end

puts "byte by byte: #{copy('BYTES', 0x1000, 0x2000, 256)} ticks"
puts "word by word: #{copy('COPY', 0x1000, 0x2000, 256)} ticks"
puts "259 bytes:    #{copy('COPY', 0x1000, 0x2000, 259)} ticks"
puts "not aligned:  #{copy('COPY', 0x1001, 0x2000, 256)} ticks"
