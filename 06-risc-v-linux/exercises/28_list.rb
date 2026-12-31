require_relative '../labs/28_model'

# Which pieces of the virtual memory lead where? Gives back rows of
# [first address, last address, real address, rights].
def list_pages(memory, root)
  rows = 1024.times.flat_map do |i|
    entry = memory.read(root + 4 * i, 4)
    next [] if entry[0] == 0
    next [[i << 22, 1 << 22, (entry >> 10) << 12, entry & 31]] if entry & 14 != 0

    table = (entry >> 10) << 12
    1024.times.filter_map do |j|
      small = memory.read(table + 4 * j, 4)
      [(i << 22) | (j << 12), 4096, (small >> 10) << 12, small & 31] if small[0] == 1
    end
  end
  # Join what's next to each other on both sides.
  rows.each_with_object([]) do |(at, size, real, rights), out|
    last = out.last
    if last && last[0] + last[1] == at && last[2] + last[1] == real && last[3] == rights
      last[1] += size
    else
      out << [at, size, real, rights]
    end
  end
end

memory = Memory.new([], size: 1 << 20)
root = 0x8001_0000
table = 0x8001_1000
entry = ->(frame, rights) { (frame >> 12 << 10) | rights }
memory.write(root + 4 * 1, entry.(table, 1), 4)
memory.write(root + 4 * 512, entry.(0x8000_0000, 15), 4)
3.times { |i| memory.write(table + 4 * i, entry.(0x8002_0000 + 4096 * i, 27), 4) }
memory.write(table + 4 * 3, entry.(0x8003_0000, 23), 4)
memory.write(table + 4 * 9, entry.(0x8002_5000, 23), 4)
list_pages(memory, root).each do |at, size, real, rights|
  puts format('%08x..%08x -> %08x  %s', at, at + size - 1, real,
              'VRWXU'.chars.each_with_index.map { |c, i| rights[i] == 1 ? c : '-' }.join)
end
