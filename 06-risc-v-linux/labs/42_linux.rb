require_relative '35_xv6'
require_relative '10_c'
require_relative '41_tree'

FILES = File.binread(File.join(IMAGES, 'linux_initramfs.cpio')).bytes
FILES_AT = 0x81a0_0000

# 32 MB with the firmware, Linux, the files that it finds when it starts,
# and the tree
def linux
  tree = our_board(memory: 32 << 20, files: FILES_AT..(FILES_AT + FILES.length),
                   orders: 'earlycon=uart8250,mmio,0x10000000 console=ttyS0 rdinit=/sbin/init')
  Computer.new(Board, {
    0x8000_0000 => program('firmware', march: 'rv32ima_zicsr_zifencei',
                                       from: %w[firmware.S serial.c tools.c divide.c]),
    0x8040_0000 => File.binread(File.join(IMAGES, 'linux_kernel.bin')).bytes,
    FILES_AT => FILES,
    0x81f0_0000 => Tree.new(tree).bytes
  })
end
