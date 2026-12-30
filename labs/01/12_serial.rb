require_relative '11_checksum'

count = H::Counter.new
edge(count, rst: 1, en: 1, up: 1, load: 1, d: 254)
check(count, q: 0, tc: 0, zero: 1)
edge(count, rst: 0, en: 0)
check(count, q: 254)
edge(count, load: 0, en: 1)
check(count, q: 255, tc: 1)
edge(count)
check(count, q: 0, zero: 1)
drive(count, up: 0)
check(count, q: 0, tc: 1)
edge(count)
check(count, q: 255)

tx = H::ShiftRegister.new
rx = H::ShiftRegister.new
sum = Checksum.new
edge(sum, clear: 0, rst: 1, valid: 0, ready: 1, byte: 0)
edge(rx, rst: 1, dir: 0, en: 0, d: 0, d_in: 0, load: 0)
[0xf8, 0x19, 0x19].each do |word|
  edge(tx, rst: 0, dir: 0, en: 0, d: word, d_in: 0, load: 1)
  edge(count, rst: 0, up: 0, load: 1, d: 7)
  bits = []
  8.times do |n|
    out = tx.get_output(:d_out)
    bits << out
    check(count, q: 7 - n, tc: n == 7 ? 1 : 0)
    edge(tx, load: 0, en: 1)
    edge(rx, rst: 0, en: 1, d_in: out)
    edge(count, load: 0, en: 1)
  end
  check(rx, q: word)
  edge(sum, rst: 0, valid: 1, byte: rx.get_output(:q))
  printf "%s -> %02X -> %02X\n", bits.join, word, sum.get_output(:total)
end
check(sum, total: 42)
edge(rx, load: 1, d: 0x81, dir: 1)
edge(rx, load: 0, d_in: 1, en: 1) { check(rx, d_out: 1) }
check(rx, q: 3, d_out: 0)
