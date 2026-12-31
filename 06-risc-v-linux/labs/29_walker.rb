require 'circt'

# Looks up a page in the tables of the memory, and marks it as used.
# If it isn't there, that's also something to remember: rights 0.
class Walker < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :root, width: 20         # where the first table is
  input :i_lost
  input :i_page, width: 20
  input :d_lost
  input :d_page, width: 20
  input :d_changes
  # The cache
  output :want
  output :at, width: 32
  output :store
  output :to_cache, width: 32
  input :from_cache, width: 32
  input :ok
  # For the TLBs
  output :learn_i
  output :learn_d
  output :page, width: 20
  output :frame, width: 20
  output :rights, width: 8

  IDLE, FIRST, SECOND, MARK, LEARN = 0, 1, 2, 3, 4
  STATE = {state: 3, for_data: 1, changes: 1, entry: 32, large: 1, at: 32, page: 20}
  STATE.each { |name, width| wire name, width: width unless %i[at page].include?(name) }

  behavior do
    want <= (state == FIRST) | (state == SECOND) | (state == MARK)
    store <= (state == MARK)
    to_cache <= entry
    learn_i <= (state == LEARN) & ~for_data
    learn_d <= (state == LEARN) & for_data
    # An entry in the first table can stand for 1024 pages at once.
    frame <= mux(large, cat(entry[29..20], page[9..0]), entry[29..10])
    crooked = large & (entry[19..10] != 0)
    good = entry[0] & (entry[1] | entry[3]) & ~(entry[2] & ~entry[1]) & ~crooked
    rights <= mux(good, entry[7..0], lit(0, width: 8))
  end

  sequential clock: :clk, reset: :rst, reset_values: STATE.transform_values { 0 } do
    to = ->(number) { lit(number, width: 3) }
    starts = (state == IDLE) & (i_lost | d_lost)
    which = mux(d_lost, d_page, i_page)
    got = ok & ((state == FIRST) | (state == SECOND))
    e = from_cache
    a_page = e[1] | e[3]
    deeper = got & (state == FIRST) & e[0] & ~a_page & ~e[2]
    # Does it need a new mark? A for used, D for changed.
    useful = e[0] & mux(for_data, mux(changes, e[2], a_page), e[3])
    marks = got & useful & (~e[6] | (changes & ~e[7]))

    state <= mux(starts, to.(FIRST),
             mux(deeper, to.(SECOND),
             mux(marks, to.(MARK),
             mux(got | ((state == MARK) & ok), to.(LEARN),
             mux(state == LEARN, to.(IDLE), state)))))
    for_data <= mux(starts, d_lost, for_data)
    changes <= mux(starts, d_lost & d_changes, changes)
    page <= mux(starts, which, page)
    large <= mux(starts, lit(1, width: 1), mux(deeper, lit(0, width: 1), large))
    at <= mux(starts, cat(root, which[19..10], lit(0, width: 2)),
          mux(deeper, cat(e[29..10], page[9..0], lit(0, width: 2)), at))
    marked = e | cat(lit(0, width: 24), changes, lit(0b1000000, width: 7))
    entry <= mux(got, mux(marks, marked, e), entry)
  end
end
