require_relative '35_xv6'

# What does the table of a running program look like? The words come from
# the chips of the memory. Newer ones may still be in the cache, but a
# table that was made long ago has been written back.
def pages(computer, root)
  1024.times.flat_map do |i|
    entry = computer.word(root + 4 * i)
    next [] if entry[0] == 0

    table = (entry >> 10) << 12
    1024.times.filter_map do |k|
      leaf = computer.word(table + 4 * k)
      [(i << 22) | (k << 12), (leaf >> 10) << 12, leaf & 255] if leaf[0] == 1
    end
  end
end

def show(rows)
  # Pages in a row with the same rights take one line only.
  groups = rows.slice_when { |a, b| b[0] != a[0] + 4096 || b[1] != a[1] + 4096 || (b[2] ^ a[2]) & 0x1e != 0 }
  many = groups.to_a
  many.each_with_index do |group, i|
    puts "  ... (#{many.length - 9} more like this)" if i == 7 && many.length > 10
    next if i.between?(7, many.length - 3) && many.length > 10

    from, frame, rights = group.first
    letters = 'VRWXU'.chars.each_with_index.map { |c, bit| rights[bit] == 1 ? c : '-' }.join
    printf "  %08x..%08x -> %08x  %s  %d pages\n", from, group.last[0] + 4095, frame, letters, group.length
  end
end

computer = xv6
wait_for(computer, '$ ')
computer.type("cat\n")                    # cat waits for a line, so it stays
roots = []
20_000.times do
  computer.go(500)
  root = computer.inside('csr__root') << 12
  roots << root unless roots.include?(root)
end
roots.each do |root|
  puts format('The table at %08x:', root)
  rows = pages(computer, root)
  show(rows)
end
