require_relative '../labs/25_start'
require_relative '../labs/03_change'

# Look at C7, C6 and so on down to C1.
ALL_SLOTS = FULL_ROM.sub(/^ *LOOK:   LDA .*?(?=^ *NODISK:)/m, <<~'END')
  LOOK:   LDA #0
          STA $3C
          LDX #$C7
  SLOT1:  STX $3D
          LDY #1
          LDA ($3C),Y
          CMP #$20
          BNE NOTHIS
          LDY #3
          LDA ($3C),Y
          BNE NOTHIS
          LDY #5
          LDA ($3C),Y
          CMP #$03
          BNE NOTHIS
          JMP ($3C)
  NOTHIS: DEX
          CPX #$C0
          BNE SLOT1
END
raise if ALL_SLOTS == FULL_ROM

bytes, place = program_of(FIRST_PROGRAM, 1)
[6, 5].each do |slot|
  board = AppleII
  if slot != 6
    board = change('24_board.rb', 'AppleII', "Slot#{slot}", {
      'mux(card_rom[6] | card_box[6]' => "mux(card_rom[#{slot}] | card_box[#{slot}]",
      'disk_box <= card_box[6]' => "disk_box <= card_box[#{slot}]",
      'last & card_box[6]' => "last & card_box[#{slot}]"
    })
  end
  # The program calls itself with JSR, so it has to know its page.
  here = assemble(BOOT_ROM.sub('.ORG $C600', ".ORG $C#{slot}00"))
         .fetch(0xc000 + slot * 256)
  desk = Desk.new(board, {rom__bytes: rom_of(ALL_SLOTS), disk__program: here,
                          drive__surface: starting_disk(bytes, place: place)}, KEYS_UP)
  desk.pictures(56)
  puts "slot #{slot}: #{desk.letters[1]}"
end

# An empty disk
desk = Desk.new(AppleII, {rom__bytes: rom_of(FULL_ROM), disk__program: boot_card,
                          drive__surface: [0]}, KEYS_UP)
desk.pictures(60)
puts format('an empty disk: the processor is at %04X', desk.look(:cpu__pc_out))
