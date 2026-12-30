require_relative '03_model'
require_relative '03_asm'

# The same load, with the number found in eight different ways.
WAYS = ['LDA #$20', 'LDA $20', 'LDA $20,X', 'LDA $0320', 'LDA $0320,X',
        'LDA $0320,Y', 'LDA ($20,X)', 'LDA ($20),Y']

def memory_for(line)
  memory = Array.new(65_536, 0)
  assemble(" .ORG $0200\n #{line}").each { |start, bytes| memory[start, bytes.length] = bytes }
  memory[0x20, 6] = [0x10, 0x03, 0x00, 0x00, 0x30, 0x03]
  (0x0300..0x03ff).each { |box| memory[box] = box - 0x0300 }
  memory
end

if $PROGRAM_NAME == __FILE__
  WAYS.each do |line|
    model = Model.new(memory_for(line), 0x0200)
    model.x = 4
    model.y = 2
    model.step
    bytes = model.memory[0x0200, model.pc - 0x0200]
    puts format('%-12s %-8s  from %04X: %02X  %d cycles', line,
                bytes.map { |byte| format('%02X', byte) }.join(' '),
                model.log.last[1], model.a, model.log.length)
  end
end
