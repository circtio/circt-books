require_relative '28_model'

# Two tables for a small program. An entry has the number of a frame
# above, and the rights below.
V, R, W, X, U = 1, 2, 4, 8, 16
def entry(frame, rights) = (frame >> 12 << 10) | rights

memory = Memory.new([], size: 1 << 20)
ROOT = 0x8001_0000
TABLE = 0x8001_1000
memory.write(ROOT + 4 * 1, entry(TABLE, V), 4)
memory.write(TABLE + 4 * 0, entry(0x8002_0000, V | R | X | U), 4)
memory.write(TABLE + 4 * 1, entry(0x8002_5000, V | R | W | U), 4)
memory.write(TABLE + 4 * 5, entry(0x8002_3000, V | R | W), 4)

model = Model.new(memory)
model.csr[SATP] = 0x8000_0000 | ROOT >> 12

try = lambda do |address, kind, mode|
  model.mode = mode
  answer = begin
    format('%08x', model.translate(address, kind))
  rescue Trap => e
    "cause #{e.cause}"
  end
  printf "%08x = %d | %d | %03x   %-5s  mode %d   %s\n",
         address, address >> 22, address[12, 10], address & 4095, kind, mode, answer
end

try.call(0x0040_0010, :run, 0)
try.call(0x0040_1abc, :write, 0)
try.call(0x0040_0010, :write, 0)       # the program would change itself
try.call(0x0040_5000, :read, 0)        # that's for the kernel
try.call(0x0040_5000, :read, 1)
try.call(0x0040_2000, :read, 0)        # no entry
try.call(0x0080_0000, :read, 0)        # not even a table
puts format('entry of the page that was written: %08x', memory.read(TABLE + 4, 4))
