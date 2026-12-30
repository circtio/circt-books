require_relative '../labs/26_two'

# Send a whole word over the cable. Both sides take an interrupt for each
# byte, and the leader waits a moment before the next one, so that the
# other side has time to get ready.
WORD = <<~'END'
          .ORG $58
          JP GOT
          .ORG $100
          LD SP,$DFFF
          LD DE,TEXT
          LD HL,$C000
          XOR A
          LDH ($0F),A
          LD A,8
          LDH ($FF),A
          CALL SEND
          EI
  SLEEP:  HALT
          NOP
          JR SLEEP
  SEND:   LD A,HOW
          CP $81
          JR NZ,READY
          LD B,20
  LINGER: DEC B
          JR NZ,LINGER
  READY:  LD A,(DE)
          INC DE
          LDH ($01),A
          LD A,HOW
          LDH ($02),A
          RET
  GOT:    LDH A,($01)
          LD (HL+),A
          CALL SEND
          RETI
END
program = lambda do |text, how|
  asm(WORD + "TEXT: .BYTE #{text.bytes.join(',')},0,0\n", {'HOW' => how})
end
desk = Pocket.new(Pair, {boy__boot__bytes: quick_boot, other__boot__bytes: quick_boot,
                         cart__rom: program.('MORNING', 0x81),
                         other_cart__rom: program.('EVENING', 0x80)}, {keys: 0})
got = {boy: '', other: ''}
12_000.times do
  got.each_key do |name|
    if desk.look(:"#{name}__cpu__wr") == 1 && (0xc000..0xc006).cover?(desk.look(:"#{name}__cpu__addr_out"))
      got[name] += desk.look(:"#{name}__cpu__data_out").chr
    end
  end
  desk.run(4)
end
got.each { |name, text| puts "#{name} got #{text}" }
