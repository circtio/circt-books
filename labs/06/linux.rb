require_relative 'firmware'
$stdout.sync = true

def shell_step(cpu, symbols, seen)
  name = symbols[cpu.read_pc]
  if cpu.sim.peek('debug_inst') == A.ecall && cpu.sim.peek('priv_mode') == 0
    name = "ecall #{cpu.read_reg(17)}"
  end
  (seen[name] ||= []) << cpu.clock_count if name
  cpu.clock_cycle
end

names = %w[handle_exception riscv_intc_irq plic_handle_irq
           serial8250_handle_irq serial8250_rx_chars do_trap_ecall_u
           __riscv_sys_read vfs_read n_tty_read
           __riscv_sys_write vfs_write n_tty_write uart_write
           serial8250_tx_chars ret_from_exception]
symbols = {}
File.foreach(image('linux_kernel.nm')) do |line|
  addr, kind, name = line.split
  symbols[addr.hex] = name if %w[T t].include?(kind) && names.include?(name)
end

with_board do |board, cpu|
  load_linux(board)
  puts format('reset %08x', cpu.read_pc)
  raise 'wrong entry' unless cpu.read_pc == FIRMWARE
  96.times do
    break if cpu.read_pc == KERNEL
    cpu.clock_cycle
  end
  raise 'entry PC' unless cpu.read_pc == KERNEL
  raise 'boot args' unless [cpu.read_reg(10), cpu.read_reg(11)] == [0, TREE]
  printf "kernel %08x at %d\n", cpu.read_pc, cpu.clock_count

  markers = ['Linux version', 'SBI TIME', 'bootconsole [uart8250] enabled',
             'Unpacking initramfs', 'ttyS0 at MMIO', 'Run /sbin/init']
  sent = nil
  started = 0
  seen = {}
  done = false
  20_000.times do
    if sent && cpu.clock_count - started < 200_000
      8192.times { shell_step(cpu, symbols, seen) }
    else
      cpu.run_cycles(8192)
    end
    text = cpu.uart_tx_bytes.pack('C*').delete("\r")
    raise text if text.include?('Kernel panic')
    while markers.first && text.include?(markers.first)
      puts [cpu.clock_count, markers.shift].join(' ')
    end
    if !sent && markers.empty? && text.end_with?('/ # ')
      sent = text.bytesize
      started = cpu.clock_count
      puts "prompt by #{started}"
      cpu.uart_receive_text("echo $((6*7))\n")
    elsif sent && text.byteslice(sent..).include?("\n42\n/ # ")
      puts text.byteslice(sent..)
      puts "reply by #{cpu.clock_count}"
      done = true
      break
    end
  end
  seen.each { |name, times| puts [name, times.first, times.size].join(' ') }
  unless done
    raise "timeout #{markers.first}\n#{cpu.uart_tx_bytes.last(300).pack('C*')}"
  end
end
