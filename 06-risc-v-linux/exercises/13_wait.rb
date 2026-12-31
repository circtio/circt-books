require_relative '../labs/09_change'
require_relative '../labs/10_table'
require_relative '../labs/10_c'
require_relative '../labs/14_core'

# No forwarding: D waits until everything that it needs is in the registers.
change('14_core.rb', 'Core', 'Waiting', {
  'needs = (d_reads_a & (d_rs1 == x_rd)) | (d_reads_b & (d_rs2 == x_rd))' => '
    wants = ->(rd) { (d_reads_a & (d_rs1 == rd)) | (d_reads_b & (d_rs2 == rd)) }
    m_rd = m_inst[11..7]
    from_x = x_valid & x_writes & (x_rd != 0) & wants.(x_rd)
    from_m = m_valid & m_writes & (m_rd != 0) & wants.(m_rd)',
  'waits <= d_valid & x_valid & x_writes & x_late & (x_rd != 0) & needs' =>
    'waits <= d_valid & (from_x | from_m)',
  "x_now_a <= newest.(x_inst[19..15], x_a)" => "x_now_a <= x_a",
  "x_now_b <= newest.(x_inst[24..20], x_b)" => "x_now_b <= x_b"
})
{Core => 'with forwarding', Waiting => 'waiting'}.each do |type, how|
  %w[primes sort].each do |name|
    bench = Bench.new(type, program(name), start: 0x8000_0000).run
    puts format('%-16s %-7s %6d ticks, %.2f for each', how, name, bench.ticks, bench.ticks_each)
  end
end
