require_relative '03_sum'

PAIR = <<~'END'
  FIRST = $20
  SECOND = $22
  TOTAL = $24
  LEFT = $26
          .ORG $0200
          CLC
          LDA FIRST
          ADC SECOND
          STA TOTAL
          LDA FIRST+1
          ADC SECOND+1
          STA TOTAL+1
          SEC
          LDA FIRST
          SBC SECOND
          STA LEFT
          LDA FIRST+1
          SBC SECOND+1
          STA LEFT+1
  STOP:   JMP STOP
END

def pair(first, second)
  memory = fill(assemble(PAIR))
  memory[0x20, 4] = [first % 256, first / 256, second % 256, second / 256]
  model = Model.new(memory, 0x0200)
  cycles = finish(model)
  [memory[0x24] + 256 * memory[0x25], memory[0x26] + 256 * memory[0x27], cycles]
end

if $PROGRAM_NAME == __FILE__
  [[1000, 24], [0x03f8, 0x0119], [255, 1], [5, 6]].each do |first, second|
    total, left, cycles = pair(first, second)
    puts "#{first} + #{second} = #{total}, #{first} - #{second} = #{left}, #{cycles} cycles"
    raise 'wrong' if [total, left] != [first + second, (first - second) % 65_536]
  end
end
