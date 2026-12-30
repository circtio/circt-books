require_relative '17_control'
require_relative '11_checksum'

class Scanner < CIRCT::Component
  input :clk
  input :rst
  input :go
  input :count, width: 9
  input :base, width: 8
  input :ready
  input :byte, width: 8
  output :address, width: 8
  output :total, width: 8
  output :remaining, width: 9
  output :busy
  output :done
  output :bad_count
  output :take
  output :wrap
  wire :launch
  wire :active
  wire :advance
  wire :pc, width: 16
  wire :start_pc, width: 16
  wire :one, width: 16

  instance :control, ScanControl
  instance :cursor, H::ProgramCounter
  instance :sum, Checksum
  port :clk => [[:control, :clk], [:cursor, :clk], [:sum, :clk]]
  port :rst => [[:control, :rst], [:cursor, :rst], [:sum, :rst]]
  port :go => [:control, :go]
  port :count => [:control, :count]
  port [:control, :launch] => :launch
  port [:control, :busy] => :active
  port [:control, :done] => :done
  port [:control, :bad_count] => :bad_count
  port [:control, :remaining] => :remaining
  port :launch => [[:cursor, :load], [:sum, :clear]]
  port :start_pc => [:cursor, :d]
  port :one => [:cursor, :inc]
  port [:cursor, :q] => :pc
  port :active => [:sum, :valid]
  port :ready => [:sum, :ready]
  port :byte => [:sum, :byte]
  port [:sum, :total] => :total
  port [:sum, :wrap] => :wrap
  port [:sum, :take] => :advance
  port :advance => [[:cursor, :en], [:control, :advance]]

  behavior do
    start_pc <= cat(lit(0, width: 8), base)
    one <= lit(1, width: 16)
    address <= pc[7..0]
    busy <= active
    take <= advance
  end
end

if $PROGRAM_NAME == __FILE__
  s = Scanner.new
  edge(s, rst: 1, go: 0, base: 0xfe, count: 3, ready: 0, byte: 0)
  edge(s, rst: 0, go: 1)
  check(s, address: 0xfe, busy: 1, remaining: 3, total: 0)
  [[1, 0xf8], [0, 0x00], [1, 0x19], [1, 0x19]].each do |ok, x|
    edge(s, go: 0, ready: ok, byte: x) do
      printf "%02X %d %d ", *read(s, :address, :take, :wrap)
    end
    printf "%02X %d %d\n", *read(s, :total, :remaining, :done)
  end
  check(s, address: 1, busy: 0, done: 1, total: 42)
end
