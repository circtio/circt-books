require_relative 'pins'
require_relative 'platform'
$stdout.sync = true

def watch(cpu, symbols, events)
  name = symbols[cpu.read_pc]
  return unless name
  if name.start_with?('user')
    return unless cpu.sim.peek('debug_inst') == A.ecall
    name += " x17=#{cpu.read_reg(17)}"
  end
  (events[name] ||= []) << cpu.clock_count
end

with_board do |board, cpu|
  kernel = image('xv6_kernel.bin')
  words = File.binread(kernel).unpack('V*')
  patches = words.each_index.select { |i| (words[i] & 0xffff_f07f) == 0x8800_0037 }
  board.load_xv6(kernel: kernel, fs: image('xv6_fs.img'))
  raise unless cpu.read_pc == 0x8000_0000 && patches.size == 3
  patches.each do |i|
    address = 0x8000_0000 + 4 * i
    raise unless cpu.read_inst_word(address) == (0x8020_0000 | (words[i] & 4095))
    printf "patch %08x\n", address
  end

  names = %w[_entry start timerinit main uartintr consoleintr sys_read
             sys_fork sys_wait sys_exec virtio_disk_rw virtio_disk_intr
             sys_write consolewrite uartputc sys_exit]
  symbols = {}
  File.foreach(image('xv6_kernel.nm')) do |line|
    address, kind, name = line.split
    symbols[address.hex] = name if kind == 'T' && names.include?(name)
  end
  [0x1324, 0x133c, 0x1354, 0x1384, 0x410].each do |addr|
    symbols[addr] = "user #{addr.to_s(16)}"
  end
  boot = {}
  256.times do
    watch(cpu, symbols, boot)
    cpu.clock_cycle
  end
  p boot
  raise unless boot.key?('main')

  text = ''
  600.times do
    cpu.run_cycles(50_000 - cpu.clock_count % 50_000)
    text = cpu.uart_tx_bytes.pack('C*').delete("\r")
    raise text if text.include?('panic:')
    break if text.end_with?('$ ')
  end
  raise text unless text.end_with?('$ ')
  puts "prompt by #{cpu.clock_count}"
  sent = text.bytesize
  cpu.uart_receive_text("echo board\n")

  events = {}
  done = false
  100.times do
    50_000.times do
      watch(cpu, symbols, events)
      cpu.clock_cycle
    end
    text = cpu.uart_tx_bytes.pack('C*').delete("\r")
    raise text if text.include?('panic:')
    if text.byteslice(sent..).include?("\nboard\n$ ")
      done = true
      break
    end
  end
  events.each { |name, times| puts [name, times.first, times.size].join(' ') }
  puts text
  raise 'shell response' unless done
  %w[sys_fork sys_wait sys_exec sys_write sys_exit].each { |n| events.fetch(n) }
  puts "reply by #{cpu.clock_count}"
end
