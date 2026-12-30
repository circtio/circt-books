require_relative 'platform'

def archive(bytes)
  files = {}
  cursor = 0
  loop do
    header = bytes.byteslice(cursor, 110)
    raise unless header[0, 6] == '070701'
    fields = header[6..].scan(/.{8}/).map(&:hex)
    size, namesize = fields.values_at(6, 11)
    name = bytes.byteslice(cursor + 110, namesize - 1)
    break if name == 'TRAILER!!!'
    payload = (cursor + 110 + namesize + 3) & ~3
    files[name] = bytes.byteslice(payload, size)
    cursor = (payload + size + 3) & ~3
  end
  files
end

kernel = File.binread(image('linux_kernel.bin'))
offset, runtime_size = kernel.byteslice(8, 16).unpack('Q<2')
raise unless kernel.byteslice(48, 5) == 'RISCV'
raise unless offset == 0x40_0000
cpio = File.binread(image('linux_initramfs.cpio'))
tree = File.binread(image('linux_virt.dtb'))
regions = [
  [0x803f_f000, 4096], [0x8040_0000, [kernel.size, runtime_size].max],
  [0x8400_0000, cpio.size], [0x87f0_0000, tree.size]
]
limit = 0x8000_0000
regions.each do |base, size|
  raise if base < limit
  limit = base + size
  printf "%08x to %08x\n", base, limit
end
raise if limit > 0x8800_0000

files = archive(cpio)
init = files.fetch('sbin/init')
busybox = files.fetch('bin/busybox')
raise unless files.fetch('bin/sh') == 'busybox'
raise unless files.key?('dev/console')
raise unless init.start_with?("#!/bin/sh\n") && init.end_with?("exec /bin/sh\n")
raise unless init.include?('/dev/console')
raise unless busybox == File.binread(image('linux_busybox'))
raise unless busybox.start_with?("\x7fELF\x01\x01")
raise unless busybox.byteslice(18, 2).unpack1('v') == 243
flags = busybox.byteslice(36, 4).unpack1('V')
puts "#{files.size} entries, BusyBox #{busybox.size} bytes, flags #{flags}"
