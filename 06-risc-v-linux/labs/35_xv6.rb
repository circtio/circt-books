require_relative '34_desk'
require_relative '34_board'

# xv6 and its disk have been made by circt's own RISC-V example.
IMAGES = File.join(ENV.fetch('CIRCT_WORKSPACE') { raise 'where is the workspace?' },
                   'examples/riscv/software/bin')

# xv6 believes that it has 128 MB and fills all of it with ones when it
# starts. That would take the better part of an hour, so we tell it that it has 1 MB:
# wherever it says 88000000, we make that 80100000.
def smaller(bytes)
  bytes.each_slice(4).flat_map do |four|
    next four unless four.length == 4

    word = four.each_with_index.sum { |b, i| b << (8 * i) }
    word = 0x8010_0000 | (word & 0xfff) if word >> 12 == 0x88000 && word & 127 == 0x37
    [word].pack('V').bytes
  end
end

def xv6
  kernel = smaller(File.binread(File.join(IMAGES, 'xv6_kernel.bin')).bytes)
  Computer.new(Board, {0x8000_0000 => kernel})
          .insert(File.binread(File.join(IMAGES, 'xv6_fs.img')).bytes)
end

# Run until the terminal shows this text at the end.
def wait_for(computer, text, limit: 100_000_000)
  said = +''
  until said.end_with?(text)
    raise "still no #{text.inspect}: #{said}" if computer.ticks > limit

    said << computer.go(100_000).news
  end
  said
end
