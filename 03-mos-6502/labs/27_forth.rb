require_relative '23_cpu'
require_relative '03_sum'
require 'circt/sim/rust'
require 'rhdl/codegen'
require 'rhdl/sim/native/ir/simulator'

FIG = 'examples/mos6502/software/code/fig_forth/fig6502.asm'
SIMULATORS = CIRCT::Sim::Native::IR
PLAN = SIMULATORS.compiled_plan(CPU6502.to_circt_design, backend: :jit)

# FORTH expects these from the computer it's running on.
TERMINAL = <<~'END'
          .ORG $F000
  OUT:    BIT $D001        ; wait until the last letter has been taken
          BMI OUT
          STA $D000
          LDA #$80
          STA $D001
          RTS
          .ORG $F010
  IN:     LDA $D002        ; wait for a key
          BEQ IN
          PHA
          LDA #0
          STA $D002
          PLA
          RTS
          .ORG $F020
  OVER:   JMP OVER
          .ORG $FFFC
          .WORD $0380
END

# Give it our addresses and more room. If patched, move everything
# along by two boxes, as a note in the program itself advises.
def forth(patched: true)
  text = File.read(FIG)
  text = text.sub(/^MEM .*/, 'MEM =$8000').sub(/^OUTCH .*/, 'OUTCH =$F000')
  text = text.sub(/^INCH .*/, 'INCH =$F010').sub('JMP $FE00', 'JMP $F020')
  text = text.sub('LDA $C000', 'LDA #0').sub('CMP $C001', 'CMP #0')
  text = text.sub(/^; +\.org \*\+2/, ' .org *+2') if patched
  assemble(text)
end

# Type some lines, and give back everything that was printed.
def talk(program, typed, limit: 20_000_000)
  s = SIMULATORS::Simulator.new(PLAN, backend: :jit)
  s.runner_load_memory(fill(program.merge(assemble(TERMINAL))), 0, false)
  %w[irq_n nmi_n enable ready rst].each { |pin| s.poke(pin, 1) }
  s.runner_run_cycles(1)
  s.poke('rst', 0)
  keys = typed.gsub("\n", "\r").bytes
  printed = +''
  cycles = idle = 0
  while idle < 2_000_000 && cycles < limit
    s.runner_run_cycles(200)
    cycles += 200
    idle += 200
    letter, waiting, key = s.runner_read_memory(0xd000, 3, mapped: false)
    if waiting > 127
      printed << (letter & 127).chr
      s.runner_write_memory(0xd001, [0], mapped: false)
      idle = 0
    elsif key == 0 && keys.any?
      s.runner_write_memory(0xd002, [keys.shift], mapped: false)
      idle = 0
    end
  end
  [printed.delete("\r"), cycles]
ensure
  s.close if s
end

if $PROGRAM_NAME == __FILE__
  puts 'As it comes:'
  puts talk(forth(patched: false), "2 3 + .\n")[0]
  puts '', 'Moved along by two boxes:'
  text, cycles = talk(forth, <<~'END')
    2 3 + .
    : SQUARE DUP * ;
    12 SQUARE .
    : TEN 10 0 DO I . LOOP ;
    TEN
    : FIB 0 1 20 0 DO OVER . SWAP OVER + LOOP DROP DROP ;
    FIB
    HEX FF 2 * . DECIMAL
    ELEPHANT
  END
  puts text, "#{cycles} cycles"
  raise 'FORTH is unwell' unless text.include?('12 SQUARE . 144')
end
