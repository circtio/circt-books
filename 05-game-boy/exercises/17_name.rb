require_relative '../labs/02_desk'
require_relative '../labs/17_board'
require_relative '../labs/17_boot_rom'

# Another word, and it comes from the right.
text = BOOT.gsub('LDH (SCY),A', 'LDH ($43),A').gsub('LDH A,(SCY)', 'LDH A,($43)')
           .sub('LD A,100', 'LD A,160').sub('DEC A', 'INC A')
desk = Pocket.new(Console, {boy__boot__bytes: boot_rom(' HAVE FUN ', text)})
desk.pictures(50)
desk.save('ex17_name')
