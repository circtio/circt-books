require_relative '24_board'
require_relative '25_boot_rom'
require_relative '25_reset_rom'
require_relative '25_loader'
require_relative '12_typing'
require_relative '05_letters'

FIG = 'examples/mos6502/software/code/fig_forth/fig6502.asm'

# What FORTH wants from a computer, made from what our ROM has
GLUE = <<~'END'
          .ORG $0B00
  FOROUT: AND #$7F
          CMP #10          ; our screen has no use for a line feed
          BEQ NOTHING
          ORA #$80
          JMP $FDED
  NOTHING: RTS
  FORIN:  JSR $FD0C
          AND #$7F
          RTS
END

def forth_for_apple
  text = File.read(FIG)
  text = text.sub(/^ORIG .*/, 'ORIG =$0C00').sub(/^MEM .*/, 'MEM =$6000')
  text = text.sub(/^OUTCH .*/, 'OUTCH =$0B00').sub(/^INCH .*/, 'INCH =$0B0C')
  text = text.sub('JMP $FE00', 'JMP $FF69')
  text = text.sub('LDA $C000', 'LDA #0').sub('CMP $C001', 'CMP #0')
  text = text.sub(/^; +\.org \*\+2/, ' .org *+2')
  parts = assemble(GLUE).merge(assemble(text))
  last = parts.map { |start, bytes| start + bytes.length }.max
  fill(parts)[0x0b00...last]
end

if $PROGRAM_NAME == __FILE__
  disk = starting_disk(forth_for_apple, place: 0x0b00, entry: 0x0c00)
  desk = Desk.new(AppleII, {rom__bytes: rom_of(FULL_ROM), disk__program: boot_card,
                            drive__surface: disk}, KEYS_UP)
  desk.pictures(60)
  desk.pictures(2) until desk.letters.join.include?('FORTH')
  ['2 3 + .', ': SQUARE DUP * ;', '12 SQUARE .'].each do |line|
    desk.type("#{line}\r")
    desk.pictures(12)      # FORTH needs time to look up the words
  end
  puts desk.letters.join("\n").rstrip
  desk.save('28_forth')
end
