require_relative '../labs/04_model'

bytes, names = assemble(<<~END)
          li   t0, 0
          li   t1, 1
          la   t2, LIST
          li   t3, 20
  NEXT:   sw   t0, 0(t2)
          add  t4, t0, t1
          mv   t0, t1
          mv   t1, t4
          addi t2, t2, 4
          addi t3, t3, -1
          bnez t3, NEXT
  DONE:   j    DONE
  LIST:   .space 80
END
model = Model.new(Memory.new(bytes))
model.step until model.pc == names['DONE']
puts 20.times.map { |i| model.memory.read(names['LIST'] + 4 * i, 4) }.join(' ')
