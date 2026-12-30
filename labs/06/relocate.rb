$stdout.sync = true
require_relative 'firmware'

with_board do |board, cpu|
  load_linux(board)
  targets = [
    KERNEL, KERNEL + 0xc4, KERNEL + 0x404c1c,
    KERNEL + 0x40, KERNEL + 0x84, KERNEL + 0x88,
    0xc000_0088, 0xc000_009c, 0xc000_00a0, 0xc040_07be, 0xc040_4784
  ]
  mode = nil
  550_000.times do
    pc = cpu.read_pc
    if targets.first == pc
      addr, root, privilege = %w[inst_addr csr_read_data8 priv_mode].map {
        |name| cpu.sim.peek(name)
      }
      printf "%7d %08x %08x %08x %d\n", cpu.clock_count, pc, addr,
             root, privilege
      raise unless privilege == 1
      if pc == KERNEL + 0x88
        record = %w[trap_taken trap_cause trap_tval].map {
          |signal| cpu.sim.peek(signal)
        }
        printf "trap %d cause %d value %08x\n", *record
        raise unless record == [1, 12, pc]
      end
      raise if pc == 0xc000_0088 && addr != KERNEL + 0x88
      targets.shift
    end
    if targets.empty? && pc == FIRMWARE + 16
      puts "SBI #{cpu.read_reg(17)} function #{cpu.read_reg(16)}"
      mode = cpu.sim.peek('priv_mode')
      break
    end
    cpu.clock_cycle
  end
  raise targets.inspect unless targets.empty? && mode == 3
end
