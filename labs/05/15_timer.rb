require_relative '02_pins'

def timer_tick(timer, register = 1, byte = nil, ce: 1)
  edge(timer, :clk_sys, ce: ce, cpu_sel: 1, cpu_addr: register,
       cpu_wr: byte.nil? ? 0 : 1, cpu_di: byte || 0)
  drive(timer, cpu_addr: 1, cpu_wr: 0)
  read(timer, :cpu_do, :irq)
end

def timer_at_wrap
  t = wire_up(GB::Timer, reset: 1)
  edge(t, :clk_sys)
  drive(t, reset: 0)
  timer_tick(t, 2, 0x62) # TMA
  timer_tick(t, 1, 0xff) # TIMA
  timer_tick(t, 3, 5)    # enable, select bit 3
  5.times { raise 'early' unless timer_tick(t) == [0xff, 0] }
  raise 'overflow' unless timer_tick(t) == [0, 0]
  t
end

t = timer_at_wrap
3.times { raise 'delay' unless timer_tick(t) == [0, 0] }
2.times { raise 'paused' unless timer_tick(t, ce: 0) == [0, 0] }
raise 'reload' unless timer_tick(t) == [0x62, 1]
raise 'reload hold' unless timer_tick(t, ce: 0) == [0x62, 1]
raise 'TMA override' unless timer_tick(t, 2, 0x81) == [0x81, 0]

t = timer_at_wrap
raise 'cancel write' unless timer_tick(t, 1, 0x45) == [0x45, 0]
5.times { raise 'cancel' unless timer_tick(t) == [0x45, 0] }

[0, 3].each do |trigger|
  t = wire_up(GB::Timer, reset: 1)
  edge(t, :clk_sys)
  drive(t, reset: 0)
  timer_tick(t, 3, 5)
  timer_tick(t)
  raise 'before negedge' unless timer_tick(t, trigger, 0) == [0, 0]
  raise 'write edge' unless timer_tick(t) == [1, 0]
end
puts 'TIMA wrap, reload, pause, cancellation, DIV and TAC passed.'
