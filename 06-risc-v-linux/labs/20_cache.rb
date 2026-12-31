require_relative '05_ram'
require_relative '05_connect'
ram :LineWords, 1024, 32, quick: false
ram :LineNames, 64, 20

# Two ways with 64 lines of 16 words each. An address can be in either.
# What the processor stores stays here until the line is needed for
# something else. Only then it's written back.
class Cache < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  input :look, width: 12         # what will be wanted in the next tick
  input :want
  input :addr, width: 32
  input :store
  input :mask, width: 4
  input :din, width: 32
  output :word, width: 32
  output :ok
  input :forget                  # nothing in here is true any more
  input :clean                   # write back all that's been changed
  output :cleaned
  # To the large memory
  output :ask
  output :write
  output :at, width: 30
  output :to_mem, width: 32
  input :from_mem, width: 32
  input :beat
  input :over

  IDLE, OUT, IN, SCAN = 0, 1, 2, 3
  STATE = {
    state: 2, looked: 10, fresh: 1, count: 4, line: 6, page: 20, old_page: 20,
    way: 1, next_way: 1, scan: 8, scanning: 1, spoiled: 1,
    valid0: 64, valid1: 64, changed0: 64, changed1: 64
  }
  wires STATE
  wires place: 10, new_place: 10, new_word: 32, name_line: 6, hit: 1, ends: 1
  2.times do |w|
    wires "word#{w}": 32, "page#{w}": 20, "hit#{w}": 1, "we#{w}": 1, "names#{w}": 1
    connect :"words#{w}", LineWords, clk: :clk, we: :"we#{w}", to: :new_place, din: :new_word,
                                     from: :place, dout: :"word#{w}"
    connect :"pages#{w}", LineNames, clk: :clk, we: :"names#{w}", to: :line, din: :page,
                                     from: :name_line, dout: :"page#{w}"
  end

  behavior do
    idle = state == IDLE
    # Is it here, and in which way?
    name_line <= mux(idle, addr[11..6], mux(state == SCAN, scan[5..0], line))
    hit0 <= (valid0 >> name_line)[0] & (page0 == addr[31..12])
    hit1 <= (valid1 >> name_line)[0] & (page1 == addr[31..12])
    hit <= hit0 | hit1
    ok <= want & idle & hit & fresh & (looked == addr[11..2])
    found = local(:found, mux(hit1, word1, word0), width: 32)
    word <= found

    # A store changes some bytes of the word that was found.
    storing = local(:storing, ok & store, width: 1)
    merged = cat(*3.downto(0).map do |i|
      mux(mask[i], din[i * 8 + 7..i * 8], found[i * 8 + 7..i * 8])
    end)
    filling = local(:filling, (state == IN) & beat, width: 1)
    new_word <= mux(filling, from_mem, merged)
    new_place <= mux(filling, cat(line, count), addr[11..2])
    we0 <= (storing & hit0) | (filling & ~way)
    we1 <= (storing & hit1) | (filling & way)
    ends <= beat & over
    names0 <= filling & over & ~way
    names1 <= filling & over & way

    # Where do the memories look for the next tick?
    coming = mux(beat, (count + 1)[3..0], count)
    place <= mux(state == OUT, cat(line, coming), mux(idle & (ok | ~want), look[11..2], addr[11..2]))

    ask <= (state == IN) | ((state == OUT) & fresh)
    write <= (state == OUT)
    at <= cat(mux(state == OUT, old_page, page), line, lit(0, width: 4))
    to_mem <= mux(way, word1, word0)
    cleaned <= (state == SCAN) & (scan == 128)
  end

  sequential clock: :clk, reset: :rst, reset_values: STATE.transform_values { 0 } do
    is = ->(bits) { (bits >> name_line)[0] }
    to = ->(number) { lit(number, width: 2) }
    idle = state == IDLE
    miss = idle & want & ~hit

    # Take a way that's free, or else the one whose turn it is.
    chosen = mux(~is.(valid0), lit(0, width: 1), mux(~is.(valid1), lit(1, width: 1), next_way))
    dirty0 = is.(valid0) & is.(changed0)
    dirty1 = is.(valid1) & is.(changed1)
    # When everything has to be written back, scan goes through all lines.
    scan_way = scan[6]
    step = (state == SCAN) & (scan != 128)
    caught = step & mux(scan_way, dirty1, dirty0)

    written = (state == OUT) & ends
    filled = (state == IN) & ends
    state <= mux(miss, mux(mux(chosen, dirty1, dirty0), to.(OUT), to.(IN)),
             mux(idle & clean, to.(SCAN),
             mux(caught, to.(OUT),
             mux(written, mux(scanning, to.(SCAN), to.(IN)),
             mux(filled | ((state == SCAN) & ~clean), to.(IDLE), state)))))
    scanning <= mux(idle, clean & ~miss, scanning)
    scan <= mux(idle, lit(0, width: 8), mux(step & ~caught, scan + 1, scan))
    line <= mux(miss, addr[11..6], mux(caught, scan[5..0], line))
    page <= mux(miss, addr[31..12], page)
    old_page <= mux(miss, mux(chosen, page1, page0),
                mux(caught, mux(scan_way, page1, page0), old_page))
    way <= mux(miss, chosen, mux(caught, scan_way, way))
    next_way <= mux(filled, ~way, next_way)
    count <= mux((state == OUT) | (state == IN), mux(beat, count + 1, count), lit(0, width: 4))

    looked <= place
    # Something that's just being written can't be read in the same tick.
    fresh <= ~((we0 | we1) & (place == new_place)) & ~(miss | caught)

    one = lit(1, width: 64)
    here = one << addr[11..6]
    there = one << line
    none = lit(0, width: 64)
    # If we're told to forget while a line is on its way, it's of no use.
    spoiled <= ~idle & (spoiled | forget)
    new = filled & ~spoiled
    valid0 <= mux(forget, none, mux(new & ~way, valid0 | there, valid0))
    valid1 <= mux(forget, none, mux(new & way, valid1 | there, valid1))
    changes = ok & store
    changed0 <= mux(changes & hit0, changed0 | here, mux(written & ~way, changed0 & ~there, changed0))
    changed1 <= mux(changes & hit1, changed1 | here, mux(written & way, changed1 & ~there, changed1))
  end
end
