require_relative 'on_model'

TEN = <<~'END'
          .ORG $0200
          ASL A            ; twice the number
          STA $40
          ASL A
          ASL A            ; eight times
          CLC
          ADC $40
  STOP:   JMP STOP
END
26.times do |n|
  model, = on_model(TEN, {}, a: n)
  raise 'ten' if model.a != 10 * n
end
puts 'times ten'

DIVIDE = <<~'END'
  NUMBER = $20
  DIVISOR = $21
          .ORG $0200
          LDA #0           ; what's left over so far
          LDX #8
  NEXT:   ASL NUMBER       ; its leftmost bit goes into C
          ROL A            ; and from there into A
          CMP DIVISOR
          BCC SMALL
          SBC DIVISOR      ; C is 1 already
          INC NUMBER       ; a 1 in the answer
  SMALL:  DEX
          BNE NEXT
  STOP:   JMP STOP
END
random = Random.new(3)
times = 300.times.map do
  a, b = random.rand(256), random.rand(1..127)
  model, cycles = on_model(DIVIDE, 0x20 => [a, b])
  raise "#{a} / #{b}" if [model.memory[0x20], model.a] != a.divmod(b)

  cycles
end
puts "300 divisions, #{times.min} to #{times.max} cycles"

ONES = <<~'END'
          .ORG $0200
          LDX #0
          CMP #0
          BEQ STOP
  NEXT:   LSR A
          BCC NONE
          INX
  NONE:   CMP #0
          BNE NEXT
  STOP:   JMP STOP
END
256.times do |byte|
  model, = on_model(ONES, {}, a: byte)
  raise 'ones' if model.x != byte.to_s(2).count('1')
end
puts "ones: #{on_model(ONES, {}, a: 0)[1]} and #{on_model(ONES, {}, a: 255)[1]} cycles"
