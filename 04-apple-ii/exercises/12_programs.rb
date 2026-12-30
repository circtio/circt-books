require_relative '../labs/12_echo'

# Small letters become capitals. The hook IN points here.
CAPITALS = <<~'END'
          .ORG $D100
  BIGKEY: JSR KEYIN
          CMP #$E1
          BCC ASIS
          CMP #$FB
          BCS ASIS
          AND #$DF
  ASIS:   RTS
END
names = {}
rom = rom_of(SCREEN_ROM + KEYS_ROM +
             RESET_ROM.sub('<KEYIN', '<BIGKEY').sub('>KEYIN', '>BIGKEY') +
             ECHO + CAPITALS, names)
desk = Desk.new(AppleII, {rom__bytes: rom}, KEYS_UP)
# A keyboard with small letters
small = KEY_TABLE.each_with_index.map do |code, i|
  i < 256 && code.between?(65, 90) ? code + 32 : code
end
desk.load(:keyboard__table, small)
desk.pictures(3)
desk.type("ABC 1\r")
puts desk.letters.first(2)

# Type A to Z with less and less time in between.
[4000, 0].each do |pause|
  desk.switch_on({rom__bytes: rom}, KEYS_UP)
  desk.pictures(3)
  desk.type([*'A'..'Z'].join, pause: pause)
  desk.pictures(2)
  puts "#{pause} ticks between two keys: #{desk.letters[0]}"
end
# Now only the first of the three bytes that a key sends
desk.switch_on({rom__bytes: rom}, KEYS_UP)
desk.pictures(3)
[*'A'..'Z'].each { |key| desk.send_code(SCAN_CODES.find { |both, _| both[0] == key }[1]) }
desk.pictures(2)
puts "nothing but the codes: #{desk.letters[0]}"
