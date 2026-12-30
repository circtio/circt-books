require_relative 'frame'

def analytical(cr, ci)
  count = LIMIT
  orbit(cr, ci) { |i, x, y| count = i if x * x + y * y > 64 }
  count
end

ideal = Y_GRID.flat_map { |ci| X_GRID.map { |cr| analytical(cr, ci) } }
old = record(assembled, timing: schedule)
late = old.each_index.select { |i| old[i] != ideal[i] }
p [late.size, late.first, old[late.first], ideal[late.first]]
raise 'affected cells' unless [late.length, late.first] == [108, 97]
raise 'unexplained difference' unless late.all? { |i| old[i] == ideal[i] + 1 }

patched = assembled
(9..15).each { |n| patched[0x100 + n] = 1 }
fixed = record(patched, timing: schedule(cutoff: 8))
raise 'residual difference' unless fixed == ideal
puts 'All 1920 iteration counts now agree'
