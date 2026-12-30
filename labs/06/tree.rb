require_relative 'platform'

def properties(dtb)
  magic, size, cursor, strings = dtb.unpack('N4')
  raise unless magic == 0xd00d_feed && size == dtb.bytesize
  path = []
  result = {}
  while cursor < size
    kind = dtb.byteslice(cursor, 4).unpack1('N')
    cursor += 4
    case kind
    when 1
      last = dtb.index("\0", cursor)
      path << dtb.byteslice(cursor...last)
      cursor = (last + 4) & ~3
    when 2
      path.pop
    when 3
      length, index = dtb.byteslice(cursor, 8).unpack('N2')
      cursor += 8
      offset = strings + index
      name = dtb.byteslice(offset...dtb.index("\0", offset))
      result[(path + [name]).join('/')] = dtb.byteslice(cursor, length)
      cursor = (cursor + length + 3) & ~3
    when 4
      next
    when 9
      return result
    else
      raise "token #{kind}"
    end
  end
  raise 'missing end token'
end

props = properties(File.binread(image('linux_virt.dtb')))
uart = '/soc/serial@10000000'
cells = ->(path) { props.fetch(path).unpack('N*') }
raise unless cells.call('/memory@80000000/reg') == [0, 0x8000_0000, 0, 0x0800_0000]
raise unless cells.call('/cpus/timebase-frequency') == [10_000_000]
raise unless cells.call(uart + '/reg') == [0, 0x1000_0000, 0, 256]
raise unless cells.call(uart + '/interrupts') == [10]
raise unless cells.call('/soc/virtio_block@10001000/interrupts') == [1]
base = 0x8400_0000
limit = base + File.size(image('linux_initramfs.cpio'))
raise unless cells.call('/chosen/linux,initrd-start') == [0, base]
raise unless cells.call('/chosen/linux,initrd-end') == [0, limit]
isa = props.fetch('/cpus/cpu@0/riscv,isa').unpack1('Z*')
args = props.fetch('/chosen/bootargs').unpack1('Z*')
puts isa, args
config = File.readlines(image('linux_kernel.config'), chomp: true)
raise unless config.include?('CONFIG_CMDLINE_FORCE=y')
raise unless config.include?("CONFIG_CMDLINE=\"#{args}\"")
