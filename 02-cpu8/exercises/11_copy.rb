require_relative 'change'

COPY = <<~END
  one     = 2
  left    = 4
  from_pg = 10
  from_sl = 11
  to_pg   = 12
  to_sl   = 13
          JMP start
          AT 0x20
  start:  LDI 1
          STA one
  again:  LDA left
          JZ done
          LDA (from_pg, from_sl)
          STA (to_pg, to_sl)
          LDA from_sl
          ADD one
          STA from_sl
          JNZ next
          LDA from_pg
          ADD one
          STA from_pg
  next:   LDA to_sl
          ADD one
          STA to_sl
          JNZ count
          LDA to_pg
          ADD one
          STA to_pg
  count:  LDA left
          SUB one
          STA left
          JMP again
  done:   HLT
END

cost = [3, 4].map do |length|
  list = (1..length).map { |n| n * 11 }
  memory = fill(0 => assemble(COPY), 0x0300 => list, 4 => [length],
                10 => [0x03, 0x00, 0x05, 0x10])
  log = match(CPU.new, memory)
  raise 'not copied' unless memory[0x0510, length] == list
  log.length
end
puts "#{cost[1] - cost[0]} cycles for each byte", 'ok'
