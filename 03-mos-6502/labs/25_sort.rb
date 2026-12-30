require_relative '17_word'
require_relative '20_cpu'

SORT = <<~'END'
  LIST = $10
  SWAPPED = $20
          .ORG $0200
  PASS:   LDY #0           ; nothing swapped yet
          LDX #4
  PAIR:   LDA LIST-1,X     ; the box on the left
          CMP LIST,X       ; and the one on the right
          BCC FINE
          BEQ FINE
          PHA              ; the wrong way round, so swap them
          LDA LIST,X
          STA LIST-1,X
          PLA
          STA LIST,X
          INY
  FINE:   DEX
          BNE PAIR
          TYA
          BNE PASS
  STOP:   JMP STOP
END

# How many cycles should it take? Worked out from the lengths of the
# instructions, without running anything.
def predict(list)
  list = list.dup
  cycles = 0
  loop do
    swaps = 0
    cycles += 4                                  # LDY, LDX
    4.downto(1) do |x|
      left, right = list[x - 1], list[x]
      cycles += 8                                # LDA, CMP
      if left < right then cycles += 3           # BCC goes
      elsif left == right then cycles += 2 + 3   # BEQ goes
      else
        cycles += 2 + 2 + 3 + 4 + 4 + 4 + 4 + 2  # the swap
        list[x - 1], list[x] = right, left
        swaps += 1
      end
      cycles += x == 1 ? 2 + 2 : 2 + 3           # DEX, BNE
    end
    cycles += swaps == 0 ? 2 + 2 : 2 + 3         # TYA, BNE
    return cycles + 3 if swaps == 0              # JMP
  end
end

if $PROGRAM_NAME == __FILE__
  program = assemble(SORT)
  lists = [5, 2, 8, 1, 9].permutation.to_a + [[255, 0, 128, 127, 0], [5, 5, 5, 5, 5]]
  taken = []
  with_simulator(CPU6502) do |s|
    lists.each do |list|
      memory = fill(program.merge(0x10 => list, 0xfffc => [0, 2]))
      bench = Bench.new(s, memory, irq_n: 1, nmi_n: 1)
      cycles = finish_on(bench) - 2              # two for the reset
      raise "#{list} not sorted" if memory[0x10, 5] != list.sort
      raise "#{list}: #{cycles}, not #{predict(list)}" if cycles != predict(list)

      taken << cycles
    end
  end
  puts "#{lists.length} lists sorted, in #{taken.min} to #{taken.max} cycles, all as predicted"
end
