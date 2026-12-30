require_relative '24_board'
require_relative '23_format'
require_relative '24_read_rom'
require_relative '13_monitor_rom'
require_relative '12_typing'
require_relative '05_letters'

# Read sector 7 onto the screen, and count the failures: we read it
# four times.
ONE_SECTOR = <<~'END'
  FAILS = $50
  TRIES = $51
          .ORG $D000
  MAIN:   JSR MAKE
          LDA #0
          STA FAILS
          STA TO
          LDA #4
          STA TO+1
          LDA #7
          STA SECTOR
          LDA $C0E9        ; motor on
          LDA #4
          STA TRIES
  AGAIN:  JSR READ
          BCC GOOD1
          INC FAILS
  GOOD1:  DEC TRIES
          BNE AGAIN
          LDA $C0E8
          LDA #23
          STA CV
          JSR FIND
          LDA FAILS
          JSR PRBYTE
  STOP:   JMP STOP
END

if $PROGRAM_NAME == __FILE__
  text = page_of(['THIS CAME FROM TRACK 5, SECTOR 7.', '', 'EACH BYTE TOOK 32 CYCLES.'])
  disk = disk_of({[5, 7] => text.first(256)})
  desk = nil
  {'as it should be' => 'NOP', 'too slow' => "NOP\n NOP\n NOP"}.each do |name, slow|
    rom = rom_of(BIG_ROM + READ_ROM.sub('WAITING', slow) + ONE_SECTOR)
    parts = [{rom__bytes: rom, drive__surface: disk}, KEYS_UP]
    desk ? desk.switch_on(*parts) : desk = Desk.new(AppleII, *parts)
    desk.pictures(56)
    puts "#{name}: #{desk.letters[23]} failures", desk.letters.first(3)
  end
end
