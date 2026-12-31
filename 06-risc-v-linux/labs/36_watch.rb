require_relative '35_xv6'

# Where does each function of the kernel begin? The compiler has left a
# list: an address, a letter and a name in each line.
FUNCTIONS = File.readlines(File.join(IMAGES, 'xv6_kernel.nm'))
                .map(&:split).select { |_, kind, _| %w[t T].include?(kind) }
                .map { |at, _, name| [at.to_i(16), name] }.sort
STARTS = FUNCTIONS.to_h

# Which function does this address belong to?
def function(at) = (FUNCTIONS.reverse_each.find { |start, _| start <= at } || [0, '?'])[1]

# Go on tick by tick, and call the block after every instruction with its
# address, and with nil whenever somebody is called away.
def watch(computer, ticks)
  ticks.times do
    if computer.look(:done) == 1
      rd = computer.look(:done_rd)
      computer.x[rd] = computer.look(:done_value) if rd != 0
      yield computer.look(:done_pc)
    end
    yield nil if computer.look(:trapped) == 1
    computer.tick
  end
end
