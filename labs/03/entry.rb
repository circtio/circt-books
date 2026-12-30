require_relative 'pins'

class Entry < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Behavior
  input :clk
  input :rst
  input :sync
  input :irq_n
  input :nmi_n
  input :pc, width: 16
  input :sp, width: 8
  input :p, width: 8
  input :reply, width: 8
  output :state, width: 3
  output :old_nmi
  output :pending
  output :use_nmi
  output :saved_pc, width: 16
  output :next_sp, width: 8
  output :next_p, width: 8
  output :target, width: 16
  output :addr, width: 16
  output :byte, width: 8
  output :rw
  output :take
  output :done
  wire :request
  wire :push

  behavior do
    request <= pending | (old_nmi & ~nmi_n)
    take <= (state == 0) & sync & (request | (~irq_n & ~p[2]))
    push <= (state == 1) | (state == 2) | (state == 3)
    rw <= ~push
    done <= (state == 6)
    vector = mux(use_nmi, lit(0xfffa, width: 16), lit(0xfffe, width: 16))
    addr <= mux(push, cat(lit(1, width: 8), next_sp),
                mux(state == 5, vector + lit(1, width: 16), vector))
    byte <= mux(state == 1, saved_pc[15..8],
                mux(state == 2, saved_pc[7..0], next_p))
  end

  INIT = {state: 0, old_nmi: 1, pending: 0, use_nmi: 0, saved_pc: 0,
          next_sp: 0, next_p: 0, target: 0}
  sequential clock: :clk, reset: :rst, reset_values: INIT do
    old_nmi <= nmi_n
    pending <= request & ~take
    state <= mux(state == 0, cat(lit(0, width: 2), take),
                 mux(done, lit(0, width: 3), state + lit(1, width: 3)))
    use_nmi <= mux(take, request, use_nmi)
    saved_pc <= mux(take, pc, saved_pc)
    next_sp <= mux(take, sp, mux(push, next_sp - lit(1, width: 8), next_sp))
    copy = (p | lit(0x20, width: 8)) & lit(0xef, width: 8)
    next_p <= mux(take, copy,
                  mux(state == 3, next_p | lit(4, width: 8), next_p))
    target <= mux(state == 4, cat(lit(0, width: 8), reply),
                  mux(state == 5, cat(reply, target[7..0]), target))
  end
end

if __FILE__ == $PROGRAM_NAME
  e = Entry.new('edge')
  reset(e, nmi_n: 1, irq_n: 1, p: 0x24, sync: 1)
  edge(e, irq_n: 0)
  raise 'mask' unless e.get_output(:state).zero?
  edge(e, nmi_n: 0, sync: 0)
  raise unless e.get_output(:pending) == 1
  edge(e, nmi_n: 1, sync: 1)
  raise unless sample(e, :state, :use_nmi, :pending) == [1, 1, 0]
  puts 'Masked IRQ, remembered NMI'
end
