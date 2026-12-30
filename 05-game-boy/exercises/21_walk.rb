require_relative '../labs/21_board'
require_relative '../labs/17_console'
require_relative '../labs/21_read'

# Walk over the map with the arrows, one dot for each picture.
WALK = <<~END
          .ORG $100
          LD SP,$DFFF
          LD A,$E4
          LDH ($47),A
          LD A,$91
          LDH ($40),A
  WAIT:   LDH A,($44)
          CP 144
          JR NZ,WAIT
          CALL KEYS
          LDH A,($43)
          BIT 4,B          ; right
          JR Z,LEFT
          INC A
  LEFT:   BIT 5,B
          JR Z,SET
          DEC A
  SET:    LDH ($43),A
          LDH A,($42)
          BIT 6,B          ; up
          JR Z,DOWN
          DEC A
  DOWN:   BIT 7,B
          JR Z,SET2
          INC A
  SET2:   LDH ($42),A
  REST:   LDH A,($44)      ; only once for each picture
          CP 145
          JR NZ,REST
          JR WAIT
  #{READ_KEYS}
END
desk = console(WALK, picture: window_memory([]), pins: {keys: 0})
desk.pictures(2)
{'right' => [0x10, 20], 'down' => [0x80, 12], 'left and up' => [0x60, 5]}.each do |name, (keys, n)|
  desk.set(:keys, keys)
  desk.pictures(n)
  desk.set(:keys, 0)
  desk.pictures(1)
  puts "#{name}: scx #{desk.look(:boy__scx)}, scy #{desk.look(:boy__scy)}"
end
