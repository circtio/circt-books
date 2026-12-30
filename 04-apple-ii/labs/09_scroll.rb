require_relative '08_board'
require_relative '05_letters'
require_relative '09_screen_rom'

# Prints LINE and a number, over and over
COUNTING = <<~'END'
  COUNT = $10
          .ORG $D000
  START:  LDX #$FF
          TXS
          LDA #<COUT1
          STA OUT
          LDA #>COUT1
          STA OUT+1
          JSR HOME
          LDA #0
          STA COUNT
  LINE:   LDX #0
  NEXT:   LDA WORDS,X
          BEQ NUMBER
          ORA #$80
          JSR COUT
          INX
          BNE NEXT
  NUMBER: LDA COUNT
          LSR A
          LSR A
          LSR A
          LSR A
          ORA #$B0
          JSR COUT
          LDA COUNT
          AND #$0F
          ORA #$B0
          JSR COUT
          SED              ; count in decimal
          CLC
          LDA COUNT
          ADC #1
          STA COUNT
          CLD
          LDA #$8D
          JSR COUT
          JMP LINE
  WORDS:  .BYTE "THIS IS LINE ", 0
          .ORG $FFFC
          .WORD START
END

if $PROGRAM_NAME == __FILE__
  names = {}
  rom = rom_of(SCREEN_ROM + COUNTING, names)
  desk = Desk.new(AppleII, {rom__bytes: rom})
  desk.pictures(20)
  text = desk.letters
  puts text.first(3), '...', text.last(3)
  desk.save('09_scroll')

  # How long does one scroll take? Watch the program counter.
  until_at = lambda do |label|
    cycles = 0
    until desk.look(:cpu__pc_out) == names.fetch(label)
      desk.run(14)
      cycles += 1
    end
    cycles
  end
  until_at.('MOVED')
  until_at.('SCROLL')
  cycles = until_at.('MOVED')
  puts "one scroll: #{cycles} cycles, #{(cycles / 17_030.0).round(2)} pictures"
end
