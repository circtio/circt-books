require_relative 'image'
asm = MOS::Assembler.new
bad = asm.assemble("LDA ITEM\nITEM: NOP", START)
raise 'forward width' unless bad == [0xad, 2, 0x80, 0xea]
puts format('Operand %04X, item %04X', bad[1] | (bad[2] << 8), START + 3)
raise unless asm.assemble('LDA MISSING') == [0xa5, 0]
fixed = asm.assemble("LDA $8003\nITEM: NOP", START)
raise unless fixed == [0xad, 3, 0x80, 0xea]

begin
  asm.assemble('BNE $8082', START)
  raise 'missing range check'
rescue RuntimeError => err
  raise unless err.message.start_with?('Branch target out of range')
  puts err.message
end
raise unless asm.assemble('BNE $8081', START) == [0xd0, 0x7f]
raise unless asm.assemble('BNE $7F82', START) == [0xd0, 0x80]
