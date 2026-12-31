require_relative '18_desk'

# A desk with a real memory of 128 MB on the board, and with a terminal
class Computer < Desk
  MEMORY = 0x8000_0000

  # things: what's in the memory at the beginning, {address => bytes}
  def initialize(type, things, start: MEMORY)
    @s = SIMULATORS::Simulator.new(BOARDS[type], backend: :jit)
    things.each { |at, bytes| @s.runner_load_memory(bytes, at - MEMORY) }
    @keys = @read = 0
    switch_on(start)
  end

  def inside(name) = @s.peek("processor__core__#{name}")
  def has?(name) = @s.has_signal?("processor__core__#{name}")

  # What the chips have. The caches may have something newer.
  def word(at)
    @s.runner_read_memory(at - MEMORY, 4, mapped: false).each_with_index.sum { |v, i| v << (8 * i) }
  end

  # Press some keys
  def type(text)
    @s.write_memory('terminal__keys__cells', text.bytes, offset: @keys)
    set(:typed, @keys += text.length)
  end

  # The memory only answers when the clock runs the quick way.
  def tick = @ticks < 0 ? super : go(1)

  # Let the clock run for so many ticks
  def go(ticks)
    @s.runner_run_cycles(ticks)
    @ticks += ticks
    self
  end

  # What has been written since we looked the last time?
  def news
    all = look(:written)
    text = (@read...all).map do |i|
      set(:read_at, i)
      @s.evaluate
      look(:letter).chr
    end
    @read = all
    text.join
  end
end
