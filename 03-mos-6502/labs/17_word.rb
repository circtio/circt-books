require_relative '10_bench'

# A subroutine that doubles A. Used from several places, two levels deep.
PROGRAM = <<~'END'
          .ORG $0200
          LDX #$FF
          TXS
          LDA #3
          JSR TIMES8
          STA $40
          LDA #5
          JSR DOUBLE
          STA $41
  STOP:   JMP STOP
  TIMES8: JSR DOUBLE
          JSR DOUBLE
  DOUBLE: ASL A
          RTS
END

# Run a processor until an instruction jumps to itself.
def finish_on(bench, limit: 100_000)
  limit.times do
    here = bench.pc
    bench.step
    return bench.log.length if bench.pc == here
  end
  raise "still running after #{limit} instructions"
end

if $PROGRAM_NAME == __FILE__
  require_relative '17_cpu'
  with_simulator(CPU6502) do |s|
    memory = fill(assemble(PROGRAM))
    cycles = finish_on(Bench.new(s, memory))
    puts "3 x 8 = #{memory[0x40]}, 5 x 2 = #{memory[0x41]}, #{cycles} cycles"
    raise 'wrong' if memory[0x40, 2] != [24, 10]
  end
end
