require_relative '../labs/09_scroll'

def cycles_from(desk, from, to)
  desk.run(14) until desk.look(:cpu__pc_out) == from
  cycles = 0
  until desk.look(:cpu__pc_out) == to
    desk.run(14)
    cycles += 1
  end
  cycles
end

# A loop of its own for every line, written by Ruby
starts = line_starts(0)
fast = 23.times.map do |row|
  <<~END
            LDX #39
    L#{row}:   LDA $#{starts[row + 1].to_s(16)},X
            STA $#{starts[row].to_s(16)},X
            DEX
            BPL L#{row}
  END
end.join
quick = "          .ORG $E000\n  QUICK:  NOP\n#{fast}          NOP\n  READY:  JMP READY\n"
test = "          .ORG $D000\n  START:  JMP QUICK\n          .ORG $FFFC\n          .WORD START\n"
names = {}
desk = Desk.new(AppleII, {rom__bytes: rom_of(quick + test, names)})
puts "#{names['READY'] - names['QUICK'] - 2} bytes, " \
     "#{cycles_from(desk, names['QUICK'], names['READY'])} cycles"

# The top three lines stay. TOP is the first line that moves.
window = SCREEN_ROM.sub("PHA\n        LDX #0", "PHA\n        LDX TOP")
                   .sub('CV = $25', "CV = $25\n  TOP = $22")
raise unless window.include?('LDX TOP')

counting = COUNTING.sub("        JSR HOME\n", <<~'END')
          JSR HOME
          LDA #3
          STA TOP
END
desk = Desk.new(AppleII, {rom__bytes: rom_of(window + counting)})
desk.pictures(14)
puts desk.letters.first(5)

# E becomes 3
hooked = COUNTING.sub('<COUT1', '<CHANGE').sub('>COUT1', '>CHANGE') + <<~'END'
          .ORG $D100
  CHANGE: CMP #$C5
          BNE OTHER
          LDA #$B3
  OTHER:  JMP COUT1
END
desk = Desk.new(AppleII, {rom__bytes: rom_of(SCREEN_ROM + hooked)})
desk.pictures(5)
puts desk.letters.first(2)
