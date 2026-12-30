require_relative '01_meet'
require_relative '03_asm'

SUM = <<~'END'
  ANSWER = $40
          .ORG $0200
          LDX #0
          TXA              ; A starts at 0 too
  NEXT:   CLC
          ADC LIST,X
          INX
          CPX #3
          BNE NEXT
          STA ANSWER
  STOP:   JMP STOP
          .ORG $02FE
  LIST:   .BYTE $7F, 1, $AA
END

def fill(parts)
  memory = Array.new(65_536, 0)
  parts.each { |start, bytes| memory[start, bytes.length] = bytes }
  memory
end

# Run until an instruction jumps to itself.
def finish(model, limit: 100_000)
  limit.times do
    here = model.pc
    model.step
    return model.log.length if model.pc == here
  end
  raise "still running after #{limit} instructions"
end

if $PROGRAM_NAME == __FILE__
  memory = fill(assemble(SUM, show: true))
  model = Model.new(memory, 0x0200)
  puts
  follow_along(model, 7)
  cycles = finish(model)
  puts "answer #{memory[0x40]}, #{cycles} cycles"
  raise 'wrong sum' if memory[0x40] != 42
end
