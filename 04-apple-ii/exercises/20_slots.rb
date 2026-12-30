require_relative '../labs/20_print'
require_relative '../labs/25_reset_rom'
require_relative '../labs/03_change'

# This program finds out for itself which slot it's in.
ANY_SLOT = <<~'END'
          .ORG $C100
          PHA
          TXA
          PHA
          TYA
          PHA
          JSR $FF58        ; there's an RTS
          TSX
          LDA $0100,X      ; Cn
          ASL A
          ASL A
          ASL A
          ASL A
          TAY              ; n0
  BUSY:   LDA $C081,Y
          BMI BUSY
          TSX
          LDA $0103,X      ; the letter, below X and Y
          STA $C080,Y
          PLA
          TAY
          PLA
          TAX
          PLA
          JMP $FDF0
END
card = change('20_printer.rb', 'Printer', 'AnyPrinter',
              {'assemble(PRINTER_ROM)' => 'assemble(ANY_SLOT)'})
[1, 4].each do |slot|
  board = change('20_board.rb', 'AppleII', "InSlot#{slot}", {
    'instance :printer, Printer' => "instance :printer, #{card.name}",
    'cards <= mux(card_rom[1] | card_box[1]' =>
      "cards <= mux(card_rom[#{slot}] | card_box[#{slot}]",
    'printer_box <= card_box[1]' => "printer_box <= card_box[#{slot}]",
    'last & card_box[1]' => "last & card_box[#{slot}]"
  })
  desk = Desk.new(board, {rom__bytes: rom_of(FULL_ROM)}, KEYS_UP)
  desk.pictures(3)
  desk.type("36:00 C#{slot}\r")
  paper = desk.print_for(10)
  "FF58\r".each_char do |key|
    desk.type(key)
    paper << desk.print_for(4)
  end
  paper << desk.print_for(10)
  puts "slot #{slot}: #{paper.inspect}"
end
