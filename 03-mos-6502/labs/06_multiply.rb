require_relative '03_sum'

TIMES = <<~'END'
  ONE = $20
  OTHER = $21
  LOW = $22
          .ORG $0200
          LDA #0
          LDX #8           ; eight bits to do
  AGAIN:  LSR ONE          ; the rightmost bit goes into C
          BCC SHIFT
          CLC
          ADC OTHER
  SHIFT:  ROR A            ; the sum and its carry, one place right
          ROR LOW          ; and the bit that fell out goes here
          DEX
          BNE AGAIN
  STOP:   JMP STOP
END

def multiply(one, other)
  memory = fill(assemble(TIMES))
  memory[0x20, 2] = [one, other]
  model = Model.new(memory, 0x0200)
  cycles = finish(model)
  [model.a * 256 + memory[0x22], cycles]
end

if $PROGRAM_NAME == __FILE__
  [[6, 7], [255, 255], [0, 200], [128, 3]].each do |one, other|
    answer, cycles = multiply(one, other)
    puts "#{one} x #{other} = #{answer}, #{cycles} cycles"
    raise 'wrong' if answer != one * other
  end
  random = Random.new(42)
  300.times do
    one, other = random.rand(256), random.rand(256)
    raise "#{one} x #{other}" if multiply(one, other)[0] != one * other
  end
  puts '300 more agree'
end
