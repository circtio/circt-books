require_relative '03_model'

# Carry out some instructions, and show the registers after each.
def follow_along(model, how_many)
  how_many.times do
    cycles = model.log.length
    start = model.pc
    model.step
    name, = MEANING[model.last]
    puts format('%04X  %s  A=%02X X=%02X Y=%02X  N=%d Z=%d C=%d  %d cycles',
                start, name, model.a, model.x, model.y,
                model.n, model.z, model.c, model.log.length - cycles)
  end
end

if $PROGRAM_NAME == __FILE__
  memory = Array.new(65_536, 0)
  memory[0x0200, 13] = [0xa5, 0x0a, 0x18, 0x65, 0x0b, 0x18, 0x65, 0x0c,
                        0x85, 0x0d, 0x4c, 0x0a, 0x02]
  memory[0x000a, 3] = [0xf8, 0x19, 0x19]

  model = Model.new(memory, 0x0200)
  follow_along(model, 7)
  puts "box 000D holds #{memory[0x0d]}, after #{model.log.length} cycles"
  raise 'wrong sum' if memory[0x0d] != 42
end
