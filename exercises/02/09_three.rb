require_relative 'change'

SAME = <<~END
  a    = 10
  b    = 11
  same = 12
          JMP start
          AT 0x20
  start:  LDA a
          SUB b
          JZ equal
          LDI 0
          JMP keep
  equal:  LDI 1
  keep:   STA same
          HLT
END

DIVIDE = <<~END
  number = 10
  into   = 11
  times  = 12
  one    = 13
          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI 0
          STA times
  again:  LDA number
          JZ done
          SUB into
          STA number
          LDA times
          ADD one
          STA times
          JMP again
  done:   HLT
END

SUM = <<~END
  n     = 10
  total = 11
  one   = 13
          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI 0
          STA total
  again:  LDA n
          JZ done
          ADD total
          STA total
          LDA n
          SUB one
          STA n
          JMP again
  done:   HLT
END

[[SAME, [4, 4], 12, 1], [SAME, [4, 5], 12, 0], [DIVIDE, [21, 7], 12, 3],
 [SUM, [10, 0], 11, 55]].each do |text, numbers, box, want|
  memory = fill(0 => assemble(text), 10 => numbers)
  match(CPU.new, memory)
  raise "got #{memory[box]}, not #{want}" unless memory[box] == want
end
puts 'ok'
