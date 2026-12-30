require_relative '18_page'

def scan_page(u, page, base, n, rng)
  edge(u, go: 1, count: n, base: base, ready: 1) { check(u, take: 0) }
  done = n.zero? ? 1 : 0
  check(u, total: 0, done: done, busy: 1 - done, remaining: n)
  expected = page.rotate(base).first(n)
  stalls = 0
  expected.each_with_index do |byte, i|
    slot = (base + i) & 255
    prior = expected.first(i).sum & 255
    rng.rand(0..2).times do
      edge(u, go: 0, ready: 0) do
        check(u, take: 0, word: byte, address: slot, wrap: 0)
      end
      check(u, total: prior, remaining: n - i, address: slot, done: 0)
      stalls += 1
    end
    edge(u, go: 0, ready: 1) do
      check(u, busy: 1, remaining: n - i, word: byte, address: slot)
      check(u, take: 1, total: prior, wrap: (prior + byte) >> 8)
    end
    done = i + 1 == n ? 1 : 0
    check(u, total: (prior + byte) % 256, remaining: n - i - 1,
          busy: 1 - done, done: done)
  end
  result = expected.sum % 256
  edge(u, go: 0, ready: 0)
  check(u, busy: 0, done: 0, take: 0, total: result)
  printf "base %02X size %3d stalls %3d total %02X\n", base, n, stalls, result
  result
end

if $PROGRAM_NAME == __FILE__
  rng = Random.new(42)
  u = PageSum.new('page')
  clear_page_control(u)
  page = (0..255).to_a
  fill(u, 0, page)
  edge(u, go: 1, count: 2, base: 254)
  edge(u, go: 0, ready: 1)
  check(u, total: 254, remaining: 1)
  drive(u, clk: 0, slot: 254)
  drive(u, rst: 1)
  check(u, busy: 0, total: 0, done: 0, address: 254, word: 254)
  [257, 511].each do |n|
    edge(u, rst: 0, go: 1, count: n) { check(u, bad_count: 1) }
    check(u, busy: 0, done: 0)
  end
  scan_page(u, page, 254, 256, rng)
  page = Array.new(256) { rng.rand(256) }
  fill(u, 0, page)
  [0, 1, 2, 3, 255, 256].each do |n|
    scan_page(u, page, 255, n, rng)
  end
end
