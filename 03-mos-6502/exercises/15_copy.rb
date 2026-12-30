require_relative 'on_model'

COPY = <<~'END'
  FROM = $20
  TO = $22
  COUNT = $24              ; two bytes
          .ORG $0200
          LDY #0
          LDX COUNT+1      ; whole pages first
          BEQ REST
  PAGE:   LDA (FROM),Y
          STA (TO),Y
          INY
          BNE PAGE
          INC FROM+1
          INC TO+1
          DEX
          BNE PAGE
  REST:   CPY COUNT        ; and then what's left
          BEQ STOP
          LDA (FROM),Y
          STA (TO),Y
          INY
          BNE REST
  STOP:   JMP STOP
END
random = Random.new(5)
source = Array.new(1000) { random.rand(256) }
[0, 1, 255, 256, 257, 1000].each do |count|
  model, cycles = on_model(COPY, 0x1080 => source, 0x20 => [0x80, 0x10, 0x34, 0x40, count % 256, count / 256])
  raise count.to_s if model.memory[0x4034, 1001] != source.first(count) + [0] * (1001 - count)

  puts "#{count} bytes, #{cycles} cycles"
end
