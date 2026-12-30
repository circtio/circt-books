require_relative 'change'

PARITY = <<~END
  number = 10
  odd    = 12
  one    = 13
  two    = 14
          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI 2
          STA two
          LDI 0
          STA odd
  again:  LDA number
          JZ done
          AND one          ; the rightmost bit
          XOR odd
          STA odd
          LDA number
          DIV two          ; move the next bit into its place
          STA number
          JMP again
  done:   HLT
END

[0, 1, 0b1011, 0xff, 0x80, 0b10101].each do |n|
  memory = fill(0 => assemble(PARITY), 10 => [n])
  match(CPU.new, memory)
  raise "wrong for #{n}" unless memory[12] == n.digits(2).sum % 2
end
puts 'ok'
