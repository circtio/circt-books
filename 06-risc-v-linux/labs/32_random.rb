require_relative '29_random'

# The same, and atomic instructions as well
module Atomics
  def initialize(random, **rest)
    super
    @names += CHART.keys.select { |name| CHART[name][0] == :amo } * 2
  end

  def one(name)
    return super unless CHART[name][0] == :amo

    add('addi', 31, 31, pick([4, -4, 64, 2])) if @random.rand(4) == 0
    return add(name, register, register, 31) unless name == 'lr.w'

    add('lr.w', register, 31)
    add('sc.w', register, register, 31) if @random.rand(2) == 0
  end
end

class AtomicPages < Pages
  prepend Atomics
end
