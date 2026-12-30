require_relative '../labs/19_knob'
require_relative 'texts'
texts_from('15_plot.rb', 'PLOT_ROM', 'CURVE')

# Both knobs at once. Each round takes 32 cycles, whatever happens.
BOTH = <<~'END'
          .ORG $D000
  MAIN:   LDX #0
          LDY #0
          LDA #100
          STA $10
          LDA $C070
  ROUND:  LDA $C064        ; 4
          ASL A            ; 2: bit 7 is in C now
          TXA              ; 2
          ADC #0           ; 2: one more, if it's still running
          TAX              ; 2
          LDA $C065
          ASL A
          TYA
          ADC #0
          TAY
          DEC $10          ; 5
          BNE ROUND        ; 3
          STX $11
          STY $12
          LDA #0
          STA CH
          STA CV
          JSR FIND
          LDA $11
          JSR PRBYTE
          LDA $12
          JSR PRBYTE
          JMP MAIN
END
desk = Desk.new(AppleII, {rom__bytes: rom_of(BIG_ROM + BOTH)}, KEYS_UP)
desk.pictures(4)
[[0, 255], [60, 100], [100, 60], [255, 255]].each do |a, b|
  desk.set(:knob0, a)
  desk.set(:knob1, b)
  desk.pictures(3)
  shown = desk.letters[0][0, 4].scan(/../).map(&:hex)
  puts "knobs at #{a} and #{b}: #{shown.join(' and ')}"
end

# Draw with the knobs. The first button wipes the screen.
wipe = CURVE[/LDA #\$20.*?BNE WIPES\n.*?BNE WIPES\n/m]
DRAWING = "  FROM = $12\n          .ORG $D000\n  MAIN:   #{wipe}" + <<~'END'
          LDA $C050
          LDA $C052
          LDA $C057
  DRAW:   LDX #1
          JSR PREAD        ; 0 to 255, but there are only 192 rows
          TYA
          LSR A
          LSR A
          STA $10
          TYA
          SEC
          SBC $10
          PHA
          LDX #0
          JSR PREAD
          TYA
          TAX
          PLA
          JSR PLOT
          LDA $C061
          BMI MAIN
          JMP DRAW
END
rom = rom_of(BIG_ROM + KNOB_ROM + PLOT_ROM + DRAWING)
desk.switch_on({rom__bytes: rom}, KEYS_UP)
desk.set(:knob0, 10)
desk.set(:knob1, 20)
desk.pictures(9)
4.times do |i|
  desk.set(:knob0, 10 + 20 * i)
  desk.set(:knob1, 20 + 60 * i)
  desk.pictures(2)
end
rows = desk.rows
rows.each_with_index do |row, y|
  puts "a dot at #{row.index(1) / 2}, #{y}" if row.sum > 0
end
desk.set(:button0, 1)
desk.pictures(8)
puts "with the button down: #{desk.rows.flatten.sum / 2}"
