require_relative '../labs/13_monitor'

def monitor(rom, lines)
  @desk ? @desk.switch_on({rom__bytes: rom}, KEYS_UP) :
          @desk = Desk.new(AppleII, {rom__bytes: rom}, KEYS_UP)
  @desk.pictures(3)
  lines.each { |line| @desk.type("#{line}\r") }
  @desk.pictures(1)
  puts @desk.letters.join("\n").strip, ''
end

ALPHABET = <<~'END'
          .ORG $0300
          LDA #$C1
  MORE:   JSR $FDED
          CLC
          ADC #1
          CMP #$DB
          BNE MORE
          RTS
END
bytes = assemble(ALPHABET)[0x300].map { |byte| format('%02X', byte) }
monitor(rom_of(BIG_ROM), ["300:#{bytes.join(' ')}", '300G'])

# After the eighth box, or the last one, show the letters too. The row
# began at the last multiple of 8, or wherever the first number was.
letters = BIG_ROM.sub(/^ *LDA FIRST        ; is FIRST.*\n/) do
  <<~'END'
          LDA FIRST
          AND #7
          CMP #7
          BNE NOTYET
          JSR SIGNS
  NOTYET: LDA FIRST
  END
end
letters += <<~'END'
          .ORG $F700
  SIGNS:  LDA #$A0
          JSR COUT
          LDA FIRST
          AND #$F8
          STA $1A
          LDA FIRST+1
          STA $1B
          LDY #0
  SIGN:   LDA ($1A),Y
          ORA #$80
          CMP #$A0         ; the first 32 codes aren't letters
          BCS PRINTED
          LDA #$AE
  PRINTED: JSR COUT
          INY
          CPY #8
          BNE SIGN
          LDY #0
          RTS
END
monitor(rom_of(letters), ['F700.F70F', '300:C8 C5 CC CC CF', '300.307'])

# 400<300.30FM copies the boxes from 300 to 30F to 400.
# There's no room for more in the middle of the monitor. So it jumps out
# where it would look for a colon, and comes back at BACK1.
copying = MONITOR.sub(/^ *CMP .\$BA         ; :\n *BEQ COLON\n/, <<~'END') + <<~'END'
          JMP MORE1
  BACK1:
END
          .ORG $F700
  MORE1:  CMP #$BC         ; <
          BEQ COPYTO
          CMP #$CD         ; M
          BEQ COPYIT
          CMP #$BA         ; :
          BNE NOTHING1
          JMP COLON
  NOTHING1: JMP BACK1
  COPYTO: LDA LAST
          STA $42
          LDA LAST+1
          STA $43
          LDA #0
          STA MODE
          JMP NUMBER
  COPYIT: STY $46
          LDY #0
  EACH:   LDA (FIRST),Y
          STA ($42),Y
          INC $42
          BNE SAME1
          INC $43
  SAME1:  LDA FIRST
          CMP LAST
          LDA FIRST+1
          SBC LAST+1
          BCS COPIED
          INC FIRST
          BNE EACH
          INC FIRST+1
          JMP EACH
  COPIED: LDY $46
          LDA #0
          STA MODE
          JMP NEXT1
END
raise unless copying.include?('JMP MORE1')

monitor(rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + copying),
        ['300:1 2 3 4 5', '310<300.304M', '310.317'])
