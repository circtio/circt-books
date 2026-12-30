require_relative 'on_model'

LONG = <<~'END'
          .ORG $0200
          CLC
          LDX #0
          LDY #4
  NEXT:   LDA $20,X
          ADC $24,X
          STA $28,X
          INX
          DEY
          BNE NEXT
  STOP:   JMP STOP
END

def four(number)
  4.times.map { |k| number >> 8 * k & 255 }
end

random = Random.new(1)
100.times do
  a, b = random.rand(2**31), random.rand(2**31)
  model, = on_model(LONG, 0x20 => four(a) + four(b))
  raise 'long' if model.memory[0x28, 4] != four(a + b)
end
puts '100 long sums'

NEGATE = <<~'END'
          .ORG $0200
          SEC
          LDA #0
          SBC $20
          STA $20
          LDA #0
          SBC $21
          STA $21
  STOP:   JMP STOP
END
[1, 256, 1000, 0, 0x8000].each do |number|
  model, = on_model(NEGATE, 0x20 => [number % 256, number / 256])
  answer = model.memory[0x20] + 256 * model.memory[0x21]
  raise 'negate' if answer != -number % 65_536
end
puts 'negated'
