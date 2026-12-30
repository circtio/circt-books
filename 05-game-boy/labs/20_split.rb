require_relative '21_board'
require_relative '17_console'

# The clouds move slowly and the ground fast, and the water waves. The
# program is woken in the middle of the picture, and changes SCX there.
SPLIT = <<~'END'
          .ORG $40
          JP DONE
          .ORG $48
          JP LINE
          .ORG $100
          LD A,0
          LD ($C000),A     ; how far the ground is
          LD ($C001),A     ; and the clouds
          LD A,$E4
          LDH ($47),A
          LD A,47
          LDH ($45),A      ; wake me in line 47
          LD A,$40
          LDH ($41),A
          XOR A
          LDH ($0F),A
          LD A,3
          LDH ($FF),A
          LD A,$91
          LDH ($40),A
          EI
  SLEEP:  HALT
          NOP
          JR SLEEP

  DONE:   PUSH AF          ; the picture is over
          LD A,($C000)
          ADD A,2
          LD ($C000),A
          SRL A
          SRL A
          LDH ($43),A      ; for the upper part of the next one
          POP AF
          RETI

  LINE:   PUSH AF          ; line 47 has begun
          LD A,($C000)
          LDH ($43),A
          POP AF
          RETI
END

if $PROGRAM_NAME == __FILE__
  desk = console(SPLIT, picture: window_memory([]), pins: {keys: 0})
  desk.pictures(30)
  desk.save('20_split')
end
