require_relative '../labs/04_land'
require_relative '../labs/04_picture'
require_relative '../labs/04_screen'

# Two pictures of the water. Only one tile is different: its dots have
# been pushed two places to the right, and what falls out comes in again.
memory = land_memory
box = 16 * LAND_TILES.keys.index('~')
Machine = picture_machine(:Picture, Screen)
first = Pocket.new(Machine, {video__bytes: memory}, {bgp: 0xe4})
first.pictures(2)
rows = first.rows
moved = memory.dup
moved[box, 16] = memory[box, 16].map { |byte| byte / 4 + byte % 4 * 64 }
first.switch_on({video__bytes: moved}, {bgp: 0xe4})
first.pictures(2)
changed = rows.zip(first.rows).sum { |a, b| a.zip(b).count { |x, y| x != y } }
puts "16 bytes were written, and #{changed} dots are different"

# Night: the shades the other way around
first.set(:bgp, 0b00011011)
first.pictures(2)
first.save('ex04_night')
