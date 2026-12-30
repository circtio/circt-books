require_relative '../labs/24_read'
require_relative '../labs/25_loader'

# Note the numbers of 20 sectors as they go past, then print them.
LISTED = <<~'END'
          .ORG $D000
  MAIN:   LDA $C0E9
          LDX #0
  WATCH:  LDA #$96
          JSR MARK
          LDY #5
  SKIP1:  JSR BYTE         ; two each for volume and track
          DEY
          BNE SKIP1        ; the fifth is half of the sector
          SEC
          ROL A
          STA HOLD
          JSR BYTE
          AND HOLD
          STA $60,X
          INX
          CPX #20
          BNE WATCH
          LDA $C0E8
          LDX #0
  PRINT1: LDA $60,X
          JSR PRHEX
          INX
          CPX #20
          BNE PRINT1
  STOP:   JMP STOP
END
rom = rom_of(BIG_ROM + READ_ROM.sub('WAITING', 'NOP') + LISTED)
desk = nil
{'in order' => (0..15).to_a, 'every other one' => ORDER}.each do |name, order|
  parts = [{rom__bytes: rom, drive__surface: disk_of({}, order)}, KEYS_UP]
  desk ? desk.switch_on(*parts) : desk = Desk.new(AppleII, *parts)
  desk.pictures(24)
  puts "#{name}: #{desk.letters[0]}"
end
