require_relative '24_board'
require_relative '25_boot_rom'
require_relative '25_reset_rom'
require_relative '25_loader'
require_relative '12_typing'
require_relative '05_letters'

# Twelve pages of program. Only the first does anything.
FIRST_PROGRAM = <<~'END'
          .ORG $0C00
          LDA $C030        ; a click, to say that we're here
          LDX #0
  NEXT:   LDA WORDS,X
          BEQ DONE
          ORA #$80
          JSR $FDED
          INX
          BNE NEXT
  DONE:   JMP $FF69
  WORDS:  .BYTE "THIS PROGRAM CAME FROM A DISK", 13, 0
END

def program_of(text, pages)
  start, bytes = assemble(text).first
  [bytes + [0] * (pages * 256 - bytes.length), start]
end

if $PROGRAM_NAME == __FILE__
  bytes, place = program_of(FIRST_PROGRAM, 12)
  desk = nil
  orders = {'every other sector' => ORDER, 'one after the other' => (0..15).to_a}
  orders.each do |name, order|
    parts = {rom__bytes: rom_of(FULL_ROM), disk__program: boot_card,
             drive__surface: starting_disk(bytes, place: place, order: order)}
    desk ? desk.switch_on(parts, KEYS_UP) : desk = Desk.new(AppleII, parts, KEYS_UP)
    desk.pictures(1)
    time = 17
    until desk.look(:switches__speaker) == 1
      desk.run(14_000)
      time += 1
    end
    puts "#{name}: ready after #{(time * 14_000 / 14_318.18).round} ms"
    next unless order == ORDER

    desk.pictures(2)
    puts desk.letters.first(4)
    desk.save('25_start')
  end
end
