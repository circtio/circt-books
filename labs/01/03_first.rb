require 'circt/components'

class Accept < CIRCT::Component
  input :valid
  input :ready
  output :take

  behavior do
    take <= valid & ready
  end
end

gate = Accept.new

gate.set_input(:valid, 1)
gate.set_input(:ready, 1)
gate.propagate
puts gate.get_output(:take)

gate.set_input(:ready, 0)
gate.propagate
puts gate.get_output(:take)
