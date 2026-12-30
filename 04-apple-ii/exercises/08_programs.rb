require_relative '../labs/08_hello'

def run_rom(text, pictures: 3)
  desk = Desk.new(AppleII, {rom__bytes: rom_of(text)})
  desk.pictures(pictures)
  desk
end

desk = run_rom(HELLO.sub(/(80\n +STA) .0400,X/, '\1 $0634,X'))
puts desk.letters[12]

# How much memory is there? Try the first box of each page.
MEMORY_TEST = <<~'END'
  WHERE = $10
          .ORG $D000
  START:  LDA #0
          STA WHERE
          LDX #1           ; page 0 is ours
  PAGE:   STX WHERE+1
          LDY #0
          LDA (WHERE),Y
          PHA
          LDA #$55
          STA (WHERE),Y
          CMP (WHERE),Y
          BNE END1
          LDA #$AA
          STA (WHERE),Y
          CMP (WHERE),Y
          BNE END1
          PLA
          STA (WHERE),Y    ; put back what was there
          INX
          BNE PAGE
  END1:   TXA              ; the first page that forgets
          LSR A
          LSR A
          LSR A
          LSR A
          ORA #$B0
          CMP #$BA
          BCC SHOW1
          ADC #6
  SHOW1:  STA $0400
          TXA
          AND #$0F
          ORA #$B0
          STA $0401
  STOP:   JMP STOP
          .ORG $FFFC
          .WORD START
END
desk = run_rom(MEMORY_TEST)
puts "it forgets from page #{desk.letters[0][0, 2]} on"
