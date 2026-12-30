require_relative 'on_model'

INLINE = <<~'END'
  WHERE = $20
          .ORG $0200
          JSR PRINT
          .BYTE "HELLO", 0
          JSR PRINT
          .BYTE " AGAIN", 0
  STOP:   JMP STOP

  PRINT:  PLA              ; one less than the address of the text
          STA WHERE
          PLA
          STA WHERE+1
          LDY #1
  NEXT:   LDA (WHERE),Y
          BEQ DONE
          STA $D000
          INY
          BNE NEXT
  DONE:   TYA              ; the address of the 0 is just right for RTS
          CLC
          ADC WHERE
          TAY
          LDA WHERE+1
          ADC #0
          PHA
          TYA
          PHA
          RTS
END
model, = on_model(INLINE)
puts model.log.select { |what, address,| what == 'W' && address == 0xd000 }.map { |row| row[2].chr }.join

SUMS = <<~'END'
          .ORG $0200
          LDX #$FF
          TXS
          LDA $40
          JSR SUM
          STA $41
  STOP:   JMP STOP

  SUM:    CMP #1
          BEQ DONE
          PHA              ; keep n
          SEC
          SBC #1
          JSR SUM          ; 1 + 2 + ... + (n - 1)
          STA $20
          PLA
          CLC
          ADC $20
  DONE:   RTS
END
model, = on_model(SUMS, 0x40 => [22])
lowest = model.log.select { |what, address,| what == 'W' && address.between?(0x100, 0x1ff) }.map { |row| row[1] }.min
puts "#{model.memory[0x41]}, stack down to #{format('%04X', lowest)}"

TABLE = <<~'END'
          .ORG $0200
          LDX #$FF
          TXS
          LDA $40
          JSR CHOOSE
  STOP:   JMP STOP

  CHOOSE: ASL A
          TAX
          LDA TABLE+1,X
          PHA
          LDA TABLE,X
          PHA
          RTS
  TABLE:  .WORD ONE-1, TWO-1
  ONE:    LDA #$11
          STA $41
          RTS
  TWO:    LDA #$22
          STA $41
          RTS
END
got = [0, 1].map { |n| on_model(TABLE, 0x40 => [n])[0].memory[0x41] }
raise 'table' if got != [0x11, 0x22]
puts 'jumped through the table'
