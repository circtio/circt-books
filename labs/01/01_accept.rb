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
  part = Accept.new('input')
  [[0, 0, 0], [0, 1, 0], [1, 0, 0], [1, 1, 1]].each do |v, r, want|
    part.set_input(:valid, v)
    part.set_input(:ready, r)
    part.propagate
    got = part.get_output(:take)
    puts "#{v} #{r} -> #{got}"
    raise "take should be #{want}" unless got == want
  end
end
