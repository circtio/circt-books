require_relative '20_chart'

# The control registers have numbers of 12 bits.
CSRS = {
  'mstatus' => 0x300, 'mie' => 0x304, 'mtvec' => 0x305, 'mscratch' => 0x340,
  'mepc' => 0x341, 'mcause' => 0x342, 'mtval' => 0x343, 'mip' => 0x344,
  'mcycle' => 0xb00, 'minstret' => 0xb02, 'mhartid' => 0xf14
}
REGISTERS.merge!(CSRS)
MSTATUS, MIE, MTVEC, MSCRATCH, MEPC, MCAUSE, MTVAL, MIP = CSRS.values

# Which bits can be changed?
WRITABLE = {
  MSTATUS => 0x88, MIE => 0x888, MTVEC => 0xffff_fffc, MSCRATCH => 0xffff_ffff,
  MEPC => 0xffff_fffc, MCAUSE => 0xffff_ffff, MTVAL => 0xffff_ffff, MIP => 0,
  0xb00 => 0, 0xb02 => 0, 0xf14 => 0
}
# What they say depends on the time, or on the devices.
OUTSIDE = [MIP, 0xb00, 0xb02]

# The new instructions have two new shapes: one with the number of a
# control register, and one in which all 32 bits are always the same.
SHAPES[:csr] = ->(op, f3, _, a, b, c) { pack([b, 12], [c, 5], [f3, 3], [a, 5], [op, 7]) }
SHAPES[:fixed] = ->(word, *) { word }
%w[csrrw csrrs csrrc].each_with_index do |name, i|
  CHART[name] = [:csr, 0x73, i + 1]
  CHART["#{name}i"] = [:csr, 0x73, i + 5]
end
CHART.merge!('ecall' => [:fixed, 0x73], 'ebreak' => [:fixed, 0x0010_0073],
             'mret' => [:fixed, 0x3020_0073], 'wfi' => [:fixed, 0x1050_0073])
SHORTCUTS.merge!(
  'csrr' => ->(d, n) { [['csrrs', d, n, 'x0']] },
  'csrw' => ->(n, a) { [['csrrw', 'x0', n, a]] },
  'csrs' => ->(n, a) { [['csrrs', 'x0', n, a]] },
  'csrc' => ->(n, a) { [['csrrc', 'x0', n, a]] },
  'csrwi' => ->(n, a) { [['csrrwi', 'x0', n, a]] },
  'csrci' => ->(n, a) { [['csrrci', 'x0', n, a]] }
)
