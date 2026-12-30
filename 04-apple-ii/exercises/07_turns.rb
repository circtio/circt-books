require_relative '../labs/07_board'
require_relative '../labs/05_letters'
require_relative '../labs/03_change'

# For which numbers does it work? The program counts in a box while the
# screen shows a page.
WORKING = <<~'END'
          .ORG $0300
  START:  LDX #0
  COUNT:  INC $80
          LDA $80
          STA $90,X
          INX
          CPX #8
          BNE COUNT
  STOP:   JMP STOP
          .ORG $FFFC
          .WORD START
END

good = (1..13).select do |first|
  type = change('07_board.rb', 'AppleII', "Turn#{first}",
                {'tick >= 7' => "tick >= #{first}"})
  desk = Desk.new(type, {ram__bytes: fill(assemble(WORKING))})
  desk.load(:ram__bytes, page_of(['ALL IS WELL'] * 24), at: 0x0400)
  desk.pictures(2)
  picture = desk.letters == ['ALL IS WELL'] * 24
  program = desk.look(:cpu__pc_out).between?(0x030d, 0x0310) &&
            desk.look(:cpu__a_out) == 8
  puts "tick >= #{first}: picture #{picture}, program #{program}"
  picture && program
end
puts "good: #{good.inspect}"

# One box, changed as fast as possible
FLICKER = <<~'END'
          .ORG $0300
  START:  INC $0400
          JMP START
          .ORG $FFFC
          .WORD START
END
desk = Desk.new(AppleII, {ram__bytes: fill(assemble(FLICKER))})
2.times do
  desk.pictures(2)
  puts desk.rows.first(8).map { |row| row.first(14).each_slice(2).map { |a, _| '.#'[a] }.join }, ''
end
