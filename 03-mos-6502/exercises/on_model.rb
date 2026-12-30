require_relative '../labs/03_sum'

# Run a program on the model until it jumps to itself. Gives back the
# model, with its memory, and the number of cycles.
def on_model(program, boxes = {}, registers = {})
  memory = fill(assemble(program).merge(boxes))
  model = Model.new(memory, 0x0200)
  registers.each { |name, value| model.send("#{name}=", value) }
  cycles = finish(model)
  [model, cycles]
end
