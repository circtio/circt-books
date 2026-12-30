require_relative 'pins'
require_relative 'platform'

KERNEL = 0x8040_0000
FIRMWARE = KERNEL - 4096
TREE = 0x87f0_0000
TIMER_ID = 0x5449_4d45

def load_linux(board)
  board.load_linux(kernel: image('linux_kernel.bin'),
                   dtb: image('linux_virt.dtb'),
                   initramfs: image('linux_initramfs.cpio'))
end

if __FILE__ == $PROGRAM_NAME
  with_board do |board, cpu|
    load_linux(board)
    service_test = [
      A.addi(17, 0, 16), A.addi(16, 0, 0), A.ecall, A.mv(20, 11),
      A.addi(16, 0, 3), *A.li(10, TIMER_ID), A.ecall, A.mv(21, 11),
      *A.li(17, TIMER_ID), A.addi(16, 0, 0),
      A.addi(10, 0, 700), A.addi(11, 0, 3), A.ecall,
      A.addi(17, 0, 127), A.ecall, A.mv(22, 10), A.jal(0, 0)
    ]
    cpu.load_program(service_test, KERNEL)
    raise unless cpu.read_pc == FIRMWARE
    25.times { cpu.clock_cycle }
    raise unless [cpu.read_pc, cpu.read_reg(10), cpu.read_reg(11)] ==
                 [KERNEL, 0, TREE]
    calls = []
    stores = []
    400.times do
      break if cpu.read_pc == KERNEL + (service_test.size - 1) * 4
      calls << cpu.read_reg(17) if cpu.read_pc == FIRMWARE + 16
      if cpu.sim.peek('data_we') == 1
        stores << %w[data_addr data_wdata].map { |n| cpu.sim.peek(n) }
      end
      cpu.clock_cycle
    end
    raise unless calls == [16, 16, TIMER_ID, 127]
    expected = [[0x0200_4004, 0xffff_ffff],
                [0x0200_4000, 700], [0x0200_4004, 3]]
    stores.each { |row| printf "%08x %08x\n", *row }
    raise unless stores == expected
    values = [20, 21, 22].map { |i| cpu.read_reg(i) }
    p values
    raise unless values == [2, 1, 0xffff_fffe]
  end
end
