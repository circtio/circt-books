require_relative '10_clock'

class ScanControl < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :go
  input :count, width: 9
  input :advance
  output :remaining, width: 9
  output :busy
  output :launch
  output :bad_count
  output :done

  behavior do
    idle = remaining == lit(0, width: 9)
    legal = count < lit(257, width: 9)
    request = go & idle & ~rst
    busy <= ~idle
    launch <= request & legal
    bad_count <= request & ~legal
  end
  sequential clock: :clk, reset: :rst, reset_values: {remaining: 0, done: 0} do
    zero = lit(0, width: 9)
    one = lit(1, width: 9)
    start = go & (remaining == zero) & (count < lit(257, width: 9))
    step = advance & (remaining != zero)
    remaining <= mux(start, count, mux(step, remaining - one, remaining))
    done <= (start & (count == zero)) | (step & (remaining == one))
  end
end

if $PROGRAM_NAME == __FILE__
  c = ScanControl.new
  edge(c, rst: 1, go: 0, count: 0, advance: 0)
  edge(c, rst: 0, go: 1, count: 257) { check(c, launch: 0, bad_count: 1) }
  check(c, busy: 0, done: 0)
  edge(c, count: 0) { check(c, launch: 1) }
  check(c, busy: 0, done: 1)
  edge(c, count: 2)
  check(c, remaining: 2, busy: 1, done: 0)
  edge(c, go: 1, count: 7, advance: 0) { check(c, launch: 0) }
  check(c, remaining: 2)
  edge(c, go: 0, advance: 1)
  check(c, remaining: 1, busy: 1, done: 0)
  edge(c)
  check(c, remaining: 0, busy: 0, done: 1)
  edge(c)
  check(c, remaining: 0, busy: 0, done: 0)
  puts 'Rejected 257, finished 0 and 2'
end
