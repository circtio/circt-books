require_relative 'pins'
require_relative 'platform'

disk = File.binread(image('xv6_fs.img'))
block = 1024
superblock = disk.byteslice(block, 32).unpack('V8')
magic, size, _, _, _, _, istart, = superblock
p superblock
raise unless magic == 0x1020_3040 && size * block == disk.bytesize

file = lambda do |inode|
  pos = istart * block + 64 * inode
  length, *blocks = disk.byteslice(pos + 8, 56).unpack('V14')
  indirect = blocks.pop
  if indirect != 0
    blocks.concat(disk.byteslice(block * indirect, block).unpack('V*'))
  end
  count = (length + block - 1) / block
  blocks.first(count).map do |n|
    raise unless n.between?(1, size - 1)
    disk.byteslice(n * block, block)
  end.join.byteslice(0, length)
end

directory = {}
file.call(1).scan(/.{16}/m) do |entry|
  inode, name = entry.unpack('vZ14')
  directory[name] = inode unless inode.zero?
end

calls = {
  'init' => {},
  'sh' => { 0x1324 => 1, 0x133c => 3, 0x1354 => 5, 0x1384 => 7 },
  'echo' => { 0x410 => 16 }
}
calls.each do |name, checks|
  inode = directory.fetch(name)
  elf = file.call(inode)
  raise unless elf.start_with?("\x7fELF\x01\x01")
  raise unless elf.byteslice(18, 2).unpack1('v') == 243
  entry, offset = elf.byteslice(24, 8).unpack('V2')
  stride, count = elf.byteslice(42, 4).unpack('v2')
  headers = count.times.map { |i| elf.byteslice(offset + stride * i, 32).unpack('V8') }
  segment = headers.find { |h| h[0] == 1 && entry.between?(h[2], h[2] + h[4] - 1) }
  _, file_start, va, _, len = segment
  code = elf.byteslice(file_start, len)
  printf "%s %d %d %x %x\n", name, inode, elf.size, entry, file_start
  checks.each do |pc, number|
    pair = code.byteslice(pc - va - 4, 8).unpack('V2')
    raise unless pair == [A.addi(17, 0, number), A.ecall]
    printf "  %04x x17=%d\n", pc, number
  end
end
