require_relative '02_desk'
require_relative '07_letters'
require_relative '17_boot_rom'

# A console from one of our boards, with a program in its cartridge.
# Ruby can put a picture into the memory first.
def console(program, names = {}, picture: [], pins: {}, size: 32_768)
  memories = {boy__boot__bytes: quick_boot, cart__rom: asm(program, names, size: size)}
  memories[:boy__video__bytes] = picture unless picture.empty?
  Pocket.new(Console, memories, pins)
end

class Pocket
  # Run for so many cycles, and note what the processor writes into some
  # of the boxes.
  def writes(boxes, cycles)
    seen = []
    cycles.times do
      box = look(:boy__cpu__addr_out)
      if look(:boy__cpu__wr) == 1 && boxes.include?(box)
        seen << [box, look(:boy__cpu__data_out)]
      end
      run(4)
    end
    seen
  end
end
