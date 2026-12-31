require_relative '24_chart'

# The registers for the supervisor
MORE_CSRS = {
  'sstatus' => 0x100, 'sie' => 0x104, 'stvec' => 0x105, 'sscratch' => 0x140,
  'sepc' => 0x141, 'scause' => 0x142, 'stval' => 0x143, 'sip' => 0x144,
  'medeleg' => 0x302, 'mideleg' => 0x303, 'mcounteren' => 0x306, 'scounteren' => 0x106,
  'cycle' => 0xc00, 'time' => 0xc01, 'instret' => 0xc02
}
REGISTERS.merge!(MORE_CSRS)
SSTATUS, SIE, STVEC, SSCRATCH, SEPC, SCAUSE, STVAL, SIP, MEDELEG, MIDELEG,
  MCOUNTEREN, SCOUNTEREN = MORE_CSRS.values

# The bits of mstatus that the supervisor can see
STATUS_S = 0xc0122
WRITABLE.merge!(
  MSTATUS => 0xe19aa, MIE => 0xaaa, MIP => 0x222,
  SSTATUS => STATUS_S, SIE => 0x222, STVEC => 0xffff_fffc, SSCRATCH => 0xffff_ffff,
  MEPC => 0xffff_fffe, SEPC => 0xffff_fffe, SCAUSE => 0xffff_ffff, STVAL => 0xffff_ffff, SIP => 0x2,
  MEDELEG => 0xb3ff, MIDELEG => 0x222, MCOUNTEREN => 7, SCOUNTEREN => 7,
  0xc00 => 0, 0xc01 => 0, 0xc02 => 0
)
OUTSIDE.push(SIP, 0xc00, 0xc01, 0xc02)
CHART['sret'] = [:fixed, 0x1020_0073]
