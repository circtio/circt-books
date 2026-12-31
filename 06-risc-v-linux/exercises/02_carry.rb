require_relative '../labs/04_model'

# Two numbers of 64 bits: a0 and a1, a2 and a3. The lower half comes first.
bytes, names = assemble(<<~END)
          add  a0, a0, a2
          sltu t0, a0, a2        # smaller than what was added? A carry.
          add  a1, a1, a3
          add  a1, a1, t0
  DONE:   j    DONE
END
random = Random.new(2)
1000.times do
  first, second = 2.times.map { random.rand(1 << 64) }
  model = Model.new(Memory.new(bytes))
  model.x[10], model.x[11] = first & ALL, first >> 32
  model.x[12], model.x[13] = second & ALL, second >> 32
  model.step until model.pc == names['DONE']
  sum = model.x[10] | model.x[11] << 32
  raise 'wrong' if sum != (first + second) & 0xffff_ffff_ffff_ffff
end
puts '1000 sums of 64 bits are right'
