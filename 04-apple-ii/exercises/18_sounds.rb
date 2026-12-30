require_relative '../labs/18_tune'

START_PART = SCREEN_ROM + KEYS_ROM + RESET_ROM

# Up from 120 to 40 and down again
SIREN = <<~'END'
          .ORG $D000
  MAIN:   LDX #120
  UP2:    JSR SHORT
          DEX
          CPX #40
          BNE UP2
  DOWN:   JSR SHORT
          INX
          CPX #120
          BNE DOWN
          BEQ UP2
  SHORT:  STX PITCH
          LDA #2
          STA TIME+1
          STX $1B
          JSR TONE
          LDX $1B
          RTS
END
desk = Desk.new(AppleII, {rom__bytes: rom_of(START_PART + TONE_ROM + SIREN)}, KEYS_UP)
desk.pictures(3)
sound = desk.listen(1_300_000)
puts sound.each_slice(130_000).map { |part| pitch(part).round }.join(' ')

# A quarter of the time out, for 55 rounds, and then three quarters
QUARTERS = <<~'END'
          .ORG $D000
  MAIN:   LDY #55
  LOW1:   LDA $C030        ; out
          NOP
          NOP
          NOP
          NOP
          LDA $C030        ; in again, 12 cycles later
          LDX #4
  LOW2:   DEX
          BNE LOW2
          NOP
          NOP
          DEY
          BNE LOW1         ; 46 cycles in all
          LDY #55
  HIGH1:  LDA $C030
          LDX #5
  HIGH2:  DEX
          BNE HIGH2
          NOP
          NOP
          LDA $C030        ; in again, 34 cycles later
          BIT $00
          DEY
          BNE HIGH1
          BEQ MAIN
END
desk.switch_on({rom__bytes: rom_of(START_PART + QUARTERS)}, KEYS_UP)
desk.pictures(3)
sound = desk.listen(25_000)
puts samples(sound).each_slice(12).map { |part| (part.sum / part.length).round(2) }.join(' ')
