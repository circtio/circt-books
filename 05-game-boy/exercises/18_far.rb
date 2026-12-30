require_relative '../labs/18_board'
require_relative '../labs/17_console'

# Call a subroutine in another bank, and come back to the bank that was
# there before. The caller puts the bank into B and the address into HL.
FAR = <<~'END'
          BANK = $C000     ; which one we've chosen
          .ORG $100
          LD SP,$DFFF
          LD A,1
          LD (BANK),A
          LD ($2000),A
          CALL ONE         ; lies in bank 1
  STOP:   JR STOP

  FAR:    LD A,(BANK)
          PUSH AF
          LD A,B
          LD (BANK),A
          LD ($2000),A
          CALL THERE
          POP AF
          LD (BANK),A
          LD ($2000),A
          RET
  THERE:  JP HL

          .BANK 1
  ONE:    LD A,1
          LD ($C001),A
          LD B,2
          LD HL,TWO
          CALL FAR
          LD A,3           ; only here if bank 1 is back
          LD ($C003),A
          RET

          .BANK 2
  TWO:    LD A,2
          LD ($C002),A
          RET
END
desk = console(FAR, size: 131_072)
desk.writes([0xc001, 0xc002, 0xc003], 400).each { |box, byte| puts format('%04X: %d', box, byte) }
