require_relative 'on_model'

list = {0x0320 => [3, 1, 200, 7, 90, 44, 250, 8, 0, 17, 249, 5, 60, 61, 62, 63]}

model, up = on_model(<<~'END', list)
          .ORG $0200
          LDX #0
  NEXT:   LDA $0320,X
          STA $0400,X
          INX
          CPX #10
          BNE NEXT
  STOP:   JMP STOP
END
raise 'up' if model.memory[0x0400, 10] != model.memory[0x0320, 10]

model, down = on_model(<<~'END', list)
          .ORG $0200
          LDX #9
  NEXT:   LDA $0320,X
          STA $0400,X
          DEX
          BPL NEXT
  STOP:   JMP STOP
END
raise 'down' if model.memory[0x0400, 10] != model.memory[0x0320, 10]
puts "forwards #{up} cycles, backwards #{down}"

model, cycles = on_model(<<~'END', list)
          .ORG $0200
          LDA $0320
          LDX #1
  NEXT:   CMP $0320,X
          BCS KEEP
          LDA $0320,X
  KEEP:   INX
          CPX #16
          BNE NEXT
          STA $40
  STOP:   JMP STOP
END
puts "the largest is #{model.memory[0x40]}, #{cycles} cycles"

longest = Hash.new { |hash, key| hash[key] = [] }
MEANING.each do |code, meaning|
  times = [0, 0xff].map do |index|
    model = Model.new([0] * 65_536, 0x02f8)
    model.memory[0x02f8, 3] = [code, 0x7f, 0x03]
    model.memory[0x7f, 2] = [0x80, 0x03]
    model.x = model.y = index
    model.step
    model.log.length
  end
  longest[times.max] << meaning.join(' ')
end
puts "#{longest.keys.max} cycles: #{longest[longest.keys.max].join(', ')}"
