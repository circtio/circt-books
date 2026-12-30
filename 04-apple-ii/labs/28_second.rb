require_relative '12_board'
require_relative '13_monitor_rom'
require_relative '12_typing'
require_relative '05_letters'

# The Apple II that comes with circt, with the same ROM and the same keys
$LOAD_PATH.unshift(File.expand_path('examples'))
require File.expand_path('examples/apple2/hdl')
THEIRS = RHDL::Examples::Apple2::Apple2
KEYS = "FC58\rF800\rFDED\r"

class Theirs
  def initialize(rom, ticks: 14)
    plan = SIMULATORS.compiled_plan(THEIRS.to_circt_design, backend: :jit)
    @s = SIMULATORS::Simulator.new(plan, backend: :jit, sub_cycles: ticks)
    @s.runner_load_rom(rom)
    %w[ps2_clk ps2_data reset].each { |pin| @s.poke(pin, 1) }
    run(2)
    @s.poke('reset', 0)
  end

  def run(steps) = @s.runner_run_cycles(steps)
  def look(name) = @s.peek(name)
  def page = @s.runner_read_memory(0x0400, 1024, mapped: false)

  def send_code(code)
    data = 8.times.map { |i| code[i] }
    [0, *data, data.sum.even? ? 1 : 0, 1].each do |bit|
      @s.poke('ps2_data', bit)
      run(20)
      @s.poke('ps2_clk', 0)
      run(40)
      @s.poke('ps2_clk', 1)
      run(20)
    end
  end

  def type(text)
    text.each_char do |key|
      code = SCAN_CODES[key * 2] ||
             SCAN_CODES.find { |both, _| both[0] == key }[1]
      [code, 0xf0, code].each { |byte| send_code(byte) }
      run(key == "\r" ? 60_000 : 3_000)
    end
  end
end

def lines_of(page)
  line_starts(0).map do |start|
    page[start, 40].map { |code| ((code & 63 ^ 32) + 32).chr }.join.rstrip
  end
end

if $PROGRAM_NAME == __FILE__
  rom = rom_of(BIG_ROM)
  theirs = Theirs.new(rom)
  theirs.run(60_000)
  theirs.type(KEYS)
  ours = Desk.new(AppleII, {rom__bytes: rom}, KEYS_UP)
  ours.pictures(4)
  ours.type(KEYS)
  ours.pictures(2)
  ours_text = ours.letters
  same = lines_of(theirs.page).zip(ours_text).count { |a, b| a == b }
  puts lines_of(theirs.page).first(8), "#{same} lines out of 24 are the same"
  raise 'they disagree' unless same == 24

  # And the beam: how long are a line and a picture?
  slow = Theirs.new(rom, ticks: 1)
  slow.run(300_000)
  edges = Hash.new { |all, name| all[name] = [] }
  before = {}
  260_000.times do |i|
    slow.run(1)
    %w[hbl vbl].each do |name|
      now = slow.look(name)
      edges[name] << i if now == 1 && before[name] == 0
      before[name] = now
    end
  end
  line = edges['hbl'].each_cons(2).map { |a, b| b - a }.tally
  puts "ticks from one line to the next: #{line}"
  puts "lines seen: #{edges['hbl'].length}, pictures: #{edges['vbl'].length}"
end
