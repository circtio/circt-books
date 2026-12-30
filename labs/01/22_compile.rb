require_relative '20_page'
require 'circt/sim/rust'
require 'tmpdir'

run = [
  {rst: 1},
  {put: 1, slot: 254, data: 0xf8},
  {put: 1, slot: 255, data: 0x19},
  {put: 1, slot:   0, data: 0x19},
  {go: 1, base: 254, count: 3},
  {ready: 1},
  {put: 1, slot: 255, data: 0xff},
  {ready: 1},
  {ready: 1},
  {},
  {go: 1, count: 257},
  {go: 1, count: 0},
  {}
]
ref = PageSum.new('reference')
design = CIRCT.compile(PageSum, frontend: :ruby)
pins = %i[busy done bad_count remaining take wrap total address write]
Dir.mktmpdir do |dir|
  CIRCT::Session.open(design, backend: :interpreter, cache: dir) do |s|
    run.each_with_index do |inputs, i|
      row = ref.inputs.keys.to_h { |key| [key, inputs.fetch(key, 0)] }
      [0, 1].each do |clk|
        row[:clk] = clk
        drive(ref, **row)
        row.each { |pin, x| s.poke(pin, x) }
        clk.zero? ? s.evaluate : s.commit
        probe = pins.dup
        probe << :word if i >= 4
        probe.each do |pin|
          want = ref.get_output(pin)
          got = s.peek(pin)
          next if want == got
          raise "#{i} clk #{clk} #{pin} reference #{want}, native #{got}"
        end
      end
      s.expect(:total, 42).expect(:done, 1) if i == 8
      s.expect(:total, 0).expect(:done, 1) if i == 11
    end
    puts "#{s.backend} #{s.cycle} cycles matched"
  end
end
