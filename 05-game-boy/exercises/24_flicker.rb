require_relative '../labs/24_board'
require_relative '../labs/17_console'
require_relative '../labs/22_figures'

# Twenty apples in one line. Two lists with the same apples: in one the
# left ten come first, in the other the right ten. They take turns.
apple = ->(i) { [60, 12 + 8 * i, 0x74, 0] }
lists = [(0..19).to_a, (10..19).to_a + (0..9).to_a].map { |order| order.flat_map(&apple) + [0] * 80 }
FLICKER = <<~END
          .ORG $40
          JP DONE
          .ORG $100
          LD SP,$DFFF
          LD HL,WAIT
          LD C,$80
          LD B,WEND-WAIT
  CARRY:  LD A,(HL+)
          LDH (C),A
          INC C
          DEC B
          JR NZ,CARRY
          LD A,$E4
          LDH ($47),A
          LDH ($48),A
          LD A,$10
          LD ($C000),A
          XOR A
          LDH ($0F),A
          INC A
          LDH ($FF),A
          LD A,$93
          LDH ($40),A
          EI
  SLEEP:  HALT
          NOP
          JR SLEEP
  DONE:   LD A,($C000)     ; $10 or $11: the page of the list
          XOR 1
          LD ($C000),A
          CALL $FF80
          RETI
  WAIT:   LDH ($46),A
          LD A,40
          DEC A
          JR NZ,*-1
          RET
  WEND:   NOP
          .ORG $1000
          .BYTE #{lists[0].join(',')}
          .ORG $1100
          .BYTE #{lists[1].join(',')}
END
video = window_memory([])
video[0x700, 80] = figure_tiles
desk = console(FLICKER, picture: video, pins: {keys: 0})
desk.pictures(4)
2.times do |i|
  desk.pictures(1)
  apples = (0..19).select { |n| desk.rows[46][4 + 8 * n, 8].any? { |dot| dot != 0 } }
  puts "picture #{i}: apples #{apples.minmax.join(' to ')}"
  desk.save("ex24_flicker#{i}")
end
