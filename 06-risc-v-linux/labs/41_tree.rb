# What's on our board, and where? Linux doesn't know anything about it,
# so we have to tell it.
def our_board(memory:, files:, orders:)
  yes = ''                              # some things only have to be there
  cells = {'#address-cells' => 1, '#size-cells' => 1}
  {
    **cells, 'compatible' => 'circt,book6', 'model' => 'circt,book6',
    'chosen' => {'stdout-path' => '/soc/serial@10000000', 'bootargs' => orders,
                 'linux,initrd-start' => files.begin, 'linux,initrd-end' => files.end},
    'memory@80000000' => {'device_type' => 'memory', 'reg' => [0x8000_0000, memory]},
    'reserved-memory' => {
      **cells, 'ranges' => yes, 'firmware@80000000' => {'reg' => [0x8000_0000, 0x4_0000], 'no-map' => yes}
    },
    'cpus' => {
      '#address-cells' => 1, '#size-cells' => 0, 'timebase-frequency' => 10_000_000,
      'cpu@0' => {
        'device_type' => 'cpu', 'reg' => 0, 'status' => 'okay', 'compatible' => 'riscv',
        'riscv,isa' => 'rv32imac_zicsr_zifencei', 'mmu-type' => 'riscv,sv32',
        'interrupt-controller' => {'#interrupt-cells' => 1, 'interrupt-controller' => yes,
                                   'compatible' => 'riscv,cpu-intc', 'phandle' => 1}
      }
    },
    'soc' => {
      **cells, 'compatible' => 'simple-bus', 'ranges' => yes,
      'timer@2000000' => {'compatible' => 'sifive,clint0', 'reg' => [0x200_0000, 0x1_0000],
                          'interrupts-extended' => [1, 3, 1, 7]},
      'plic@c000000' => {
        'compatible' => 'sifive,plic-1.0.0', 'reg' => [0xc00_0000, 0x400_0000], '#address-cells' => 0,
        '#interrupt-cells' => 1, 'interrupt-controller' => yes, 'interrupts-extended' => [1, 11, 1, 9],
        'riscv,ndev' => 31, 'phandle' => 2
      },
      'serial@10000000' => {'compatible' => 'ns16550a', 'reg' => [0x1000_0000, 0x100],
                            'clock-frequency' => 1_843_200, 'interrupt-parent' => 2, 'interrupts' => 10}
    }
  }
end

# The same tree as a row of bytes. 1 opens a branch, 2 closes it, 3 is a
# property, and 9 the end. The names of the properties are in a list.
class Tree
  def initialize(tree)
    @names = ''.b
    @body = ''.b
    branch('', tree)
    words(9)
  end

  def words(*list) = @body << list.pack('N*')

  def fill(text)
    @body << text.b
    @body << 0.chr * (-text.bytesize % 4)
  end

  def branch(name, things)
    words(1)
    fill("#{name}\0")
    things.each do |key, value|
      value.is_a?(Hash) ? branch(key, value) : property(key, value)
    end
    words(2)
  end

  def property(key, value)
    value = case value
            when String then value.empty? ? '' : "#{value}\0"
            else Array(value).pack('N*')
            end
    place = @names.index("#{key}\0".b) || @names.length.tap { @names << key << 0.chr }
    words(3, value.bytesize, place)
    fill(value)
  end

  # In front there's a table that says where each part begins.
  def bytes
    head = 40
    gap = 16
    body = head + gap
    names = body + @body.length
    sizes = [0xd00d_feed, names + @names.length, body, names, head, 17, 16, 0, @names.length, @body.length]
    (sizes.pack('N*') + 0.chr * gap + @body + @names).bytes
  end
end
