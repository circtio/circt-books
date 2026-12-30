require_relative '14_blocks'

class CopyBench < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  instance :copy, BlockChannel
  instance :work, GB::DPRAM
  instance :video, GB::DPRAM
  BlockChannel._port_defs.each do |spec|
    pin = spec[:name]
    if spec[:direction] == :in
      input pin, width: spec[:width]
      port pin => [:copy, pin]
    else
      output pin, width: spec[:width]
      port [:copy, pin] => pin
    end
  end

  input :probe_clk
  input :load
  input :slot, width: 13
  input :value, width: 8
  output :observed, width: 8
  output :reply, width: 8
  wire :from, width: 13
  wire :to, width: 13
  wire :low
  wire :zero, width: 8

  behavior do
    from <= source[12..0]
    to <= target[12..0]
    low <= lit(0, width: 1)
    zero <= lit(0, width: 8)
  end

  %i[work video].each do |m|
    port :clk => [m, :clock_a]
    port :probe_clk => [m, :clock_b]
    port :slot => [m, :address_b]
  end
  port :from => [:work, :address_a]
  port :low => [:work, :wren_a]
  port :zero => [:work, :data_a]
  port [:work, :q_a] => :reply
  port :to => [:video, :address_a]
  port :reply => [:video, :data_a]
  port :store => [:video, :wren_a]
  port :load => [:work, :wren_b]
  port :value => [:work, :data_b]
  port :low => [:video, :wren_b]
  port :zero => [:video, :data_b]
  port [:video, :q_b] => :observed
end

def fixture(cmd)
  b = wire_up(CopyBench, reset: 1)
  edge(b)
  drive(b, reset: 0, clk: 0)
  32.times do |n|
    edge(b, :probe_clk, load: 1, slot: 0x120 + n, value: 0x40 + n)
  end
  drive(b, probe_clk: 0, load: 0)
  registers(b, cmd)
  b
end

def inspect_bytes(b)
  (0x44f..0x470).map do |address|
    edge(b, :probe_clk, slot: address)
    b.get_output(:observed)
  end
end

def beat(b, mode, n, enable: 1)
  edge(b, lcd_mode: mode, ce: enable) do
    r, w = read(b, :request, :store)
    if n.nil?
      raise 'unexpected activity' unless [r, w] == [0, 0]
    else
      index = n / 2
      want = [0xc120 + index, 0x8450 + index]
      raise 'address' unless read(b, :source, :target) == want
      raise 'phase' unless [r, w] == (n.even? ? [1, 0] : [0, 1])
      raise 'reply' if w == 1 && b.get_output(:reply) != 0x40 + index
    end
  end
end

if $PROGRAM_NAME == __FILE__
  b = fixture(0x81)
  3.times { beat(b, 3, nil) }
  32.times do |n|
    3.times { beat(b, 0, nil, enable: 0) } if n == 9
    beat(b, 0, n)
  end
  24.times { beat(b, 0, nil) }
  half = [0, *(0x40..0x4f), *([0] * 17)]
  raise 'first block' unless inspect_bytes(b) == half
  raise 'next block' unless b.get_output(:status).zero?
  beat(b, 2, nil)
  32.times { |n| beat(b, 0, 32 + n) }
  expect = [0, *(0x40..0x5f), 0]
  raise 'completion' unless b.get_output(:status) == 0xff
  raise 'VRAM' unless inspect_bytes(b) == expect
  puts '32 bytes in two windows, no adjacent write'

  b = fixture(0x81)
  32.times { |n| beat(b, 0, n) }
  edge(b, lcd_mode: 2, wr: 1, addr: 5, din: 0)
  drive(b, wr: 0)
  32.times { beat(b, 0, nil) }
  raise 'cancel' unless b.get_output(:status) == 0x80 && inspect_bytes(b) == half

  b = fixture(0x01)
  64.times { |n| beat(b, 3, n) }
  raise 'continuous' unless inspect_bytes(b) == expect
  puts 'Cancellation preserved block one, continuous mode copied both'
end
