require_relative '../labs/21_desk'
require_relative '../labs/29_board'
require_relative '../labs/10_c'
require_relative '../labs/09_change'

# A TLB with fewer places: the upper bits of the place are always 0. The
# whole page number has to be compared then, so the entry gets longer.
def smaller(places)
  bits = (places - 1).bit_length
  slot = ->(page) { bits == 0 ? 'lit(0, width: 6)' : "cat(lit(0, width: #{6 - bits}), #{page}[#{bits - 1}..0])" }
  change('29_tlb.rb', 'Tlb', "Tlb#{places}", {
    'connect :cells, PageCells' => 'connect :cells, LongPageCells',
    'entry: 42, new_entry: 42' => 'entry: 48, new_entry: 48',
    'place <= page[5..0]' => "place <= #{slot.('page')}",
    'new_place <= new_page[5..0]' => "new_place <= #{slot.('new_page')}",
    'cat(new_page[19..6],' => 'cat(new_page,',
    'entry[41..28] == page[19..6]' => 'entry[47..28] == page'
  })
  change('29_processor.rb', 'Processor', "Processor#{places}", {'_tlb", Tlb,' => "_tlb\", Tlb#{places},"})
  change('29_board.rb', 'Board', "Board#{places}", {':processor, Processor,' => ":processor, Processor#{places},"})
end
ram :LongPageCells, 64, 48

from = %w[pages.c machine.S switch_s.S serial.c tools.c divide.c]
[64, 8, 2, 1].each do |places|
  type = places == 64 ? Board : smaller(places)
  ticks = %w[same lazy].map do |name|
    bytes = program(name, march: 'rv32im_zicsr', from: from, map: 'table_pages.ld')
    computer = Computer.new(type, {0x8000_0000 => bytes})
    computer.run(3_000_000)
    "#{name} #{computer.ticks}"
  rescue RuntimeError
    "#{name}: never finished"
  end
  puts format('%2d places: %s ticks', places, ticks.join(', '))
end
