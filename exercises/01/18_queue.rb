require_relative '../../labs/01/12_clock'

class ByteQueue < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  input :clk
  input :rst
  input :put
  input :get
  output :head, width: 4
  output :tail, width: 4
  output :empty
  output :full
  output :putting
  output :getting

  behavior do
    same_box = head[2..0] == tail[2..0]
    same_lap = head[3] == tail[3]
    empty <= same_box & same_lap
    full <= same_box & ~same_lap
    putting <= put & ~(same_box & ~same_lap)
    getting <= get & ~(same_box & same_lap)
  end

  sequential clock: :clk, reset: :rst, reset_values: {head: 0, tail: 0} do
    same_box = head[2..0] == tail[2..0]
    same_lap = head[3] == tail[3]
    one = lit(1, width: 4)
    tail <= mux(put & ~(same_box & ~same_lap), (tail + one)[3..0], tail)
    head <= mux(get & ~(same_box & same_lap), (head + one)[3..0], head)
  end
end

unit = ByteQueue.new
edge(unit, rst: 1, put: 0, get: 0)
drive(unit, rst: 0)
random = Random.new(3)
waiting = 0
times_full = 0
1000.times do
  put = random.rand(0..1)
  get = random.rand(0..1)
  can_put = put == 1 && waiting < 8
  can_get = get == 1 && waiting > 0
  edge(unit, put: put, get: get) do
    check(unit, empty: waiting == 0 ? 1 : 0, full: waiting == 8 ? 1 : 0,
          putting: can_put ? 1 : 0, getting: can_get ? 1 : 0)
  end
  times_full += 1 if waiting == 8
  waiting += 1 if can_put
  waiting -= 1 if can_get
end
puts "ok, full #{times_full} times"
