require_relative '../labs/11_keys'
require_relative '../labs/03_change'

# Room for eight letters. in and out count one bit further than the
# places, so that full and empty look different.
change('11_keyboard.rb', 'Keyboard', 'Patient', {
  "  wire :letter, width: 7\n  wire :waiting\n" => <<~'END',
    wire :first_in, width: 4
    wire :first_out, width: 4
    wire :oldest, width: 7
    wire :store
    wire :new_letter, width: 7
    wire :in_at, width: 3
    wire :out_at, width: 3
    memory :queue, depth: 8, width: 7
    sync_write :queue, clock: :clk, enable: :store, addr: :in_at, data: :new_letter
    async_read :oldest, from: :queue, addr: :out_at
  END
  "    key <= cat(waiting, letter)\n" => <<~'END',
    in_at <= first_in[2..0]
    out_at <= first_out[2..0]
    full = (first_in[2..0] == first_out[2..0]) & (first_in[3] ^ first_out[3])
    store <= fresh & ~released & (found != 0) & ~full
    new_letter <= found[6..0]
    key <= cat((first_in != first_out), oldest)
  END
  'letter: 0, waiting: 0' => 'first_in: 0, first_out: 0',
  "    typed = fresh & ~released & (found != 0)\n" => '',
  "    letter <= mux(typed, found[6..0], letter)\n" =>
    "    first_in <= mux(store, first_in + 1, first_in)\n",
  "    waiting <= typed | (waiting & ~taken)\n" =>
    "    first_out <= mux(taken & (first_in != first_out), first_out + 1, first_out)\n"
})

with_simulator(Patient) do |s|
  s.poke(:key_clk, 1).poke(:key_data, 1).poke(:taken, 0)
  s.poke(:rst, 1).step(:clk)
  s.poke(:rst, 0).evaluate
  'ABCDEFGHIJ'.each_char do |key|
    send_keys(s, frame(SCAN_CODES[key * 2]), half: 40)
  end
  out = +''
  while s.peek(:key) > 127
    out << (s.peek(:key) - 128).chr
    s.poke(:taken, 1).step(:clk).poke(:taken, 0).evaluate
  end
  puts "typed ABCDEFGHIJ and then read: #{out}"
end
