require_relative '../labs/14_flip'
require_relative '../labs/03_change'

# C019 has bit 7 set while the beam is below the picture or above it.
change('14_board.rb', 'AppleII', 'Knowing', {
  '    from_keys = mux(in_keys, key, lit(0, width: 8))' => <<~'END'.chomp
    dark = cat(line >= 192, lit(0, width: 7))
    from_keys = mux(in_keys, key,
                    mux(addr == 0xc019, dark, lit(0, width: 8)))
  END
})

PATIENT = SQUARE.sub(/^ *BEQ FIRST1\n *INY\n *FIRST1: /) do
  <<~'END'
          BEQ DARK
          INY
  DARK:   BIT $C019        ; wait until the picture is finished
          BPL DARK
          LDA $C054,Y
  END
end.sub(/^LDA .C054,Y      ; and.*\n/, '')
raise if PATIENT == SQUARE

rom = rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + PATIENT, {'FLIP' => 4})
desk = Desk.new(Knowing, {rom__bytes: rom}, KEYS_UP)
desk.pictures(4)
bad = 60.times.count do
  desk.pictures(1)
  desk.letters.join.count('*') != 64
end
puts "#{bad} pictures out of 60 aren't right"

# The upper half of page 1 and the lower half of page 2
SPLIT = <<~'END'
          .ORG $D000
  MAIN:   LDX #0
  FILL1:  LDA #$B1
          STA $0400,X
          STA $0500,X
          STA $0600,X
          STA $0700,X
          LDA #$B2
          STA $0800,X
          STA $0900,X
          STA $0A00,X
          STA $0B00,X
          INX
          BNE FILL1
  DARK1:  BIT $C019        ; wait for the bottom,
          BPL DARK1
          LDA $C054
  LIGHT1: BIT $C019        ; and then for the top
          BMI LIGHT1
          LDY #5           ; 96 lines are 6240 cycles
  WAIT1:  LDX #247
  WAIT2:  DEX
          BNE WAIT2
          DEY
          BNE WAIT1
          LDA $C055
          JMP DARK1
END
desk.switch_on({rom__bytes: rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + SPLIT)},
               KEYS_UP)
desk.pictures(5)
3.times do
  desk.pictures(1)
  puts desk.letters.map { |line| line.chars.uniq.join }.join(' ')
end
