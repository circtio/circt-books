require 'circt/components'

class Accept < CIRCT::Component
  input :valid
  input :ready
  output :take

  behavior do
    take <= valid & ready
  end
end

if $PROGRAM_NAME == __FILE__
  gate = Accept.new
  rows = [
    [0, 0, 0],
    [0, 1, 0],
    [1, 0, 0],
    [1, 1, 1]
  ]
  rows.each do |valid, ready, expected|
    gate.set_input(:valid, valid)
    gate.set_input(:ready, ready)
    gate.propagate
    take = gate.get_output(:take)
    puts "#{valid} #{ready} -> #{take}"
    raise "take should be #{expected}" unless take == expected
  end
end
