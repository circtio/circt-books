require_relative '05_ram'
require_relative '05_connect'
ram :DiskLane, 262_144, 8

# A disk with 2048 sectors of 512 bytes. It finds its orders in the
# memory, in three tables that the kernel has made: the pieces, the
# orders, and what has been done.
class Disk < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  # Its registers
  input :we
  input :at, width: 12
  input :din, width: 32
  output :dout, width: 32
  output :irq
  # Its own way to the memory
  output :want
  output :store
  output :mem_at, width: 32
  output :mask, width: 4
  output :to_mem, width: 32
  input :from_mem, width: 32
  input :ok

  # One step after the other. In each, one word is read or written.
  STEPS = %i[IDLE NEWEST ORDER HEAD_AT HEAD_NEXT KIND SECTOR DATA_AT DATA_LENGTH DATA_NEXT
             MOVE STATE_AT STATE DONE_WHICH DONE_LENGTH DONE_COUNT RING]
  STEPS.each_with_index { |name, i| const_set(name, i) }
  KEEPS = {
    step: 5, called: 1, count: 16, tables: 20, status: 8,
    first: 16, piece: 16, header: 32, writes: 1,       # the order
    place: 18, data: 32, left: 32, total: 32, state_at: 32
  }
  wires KEEPS
  wires chip_we: 1, from_chip: 32
  4.times do |i|
    wires "in#{i}": 8, "out#{i}": 8
    connect :"lane#{i}", DiskLane, clk: :clk, we: :chip_we, to: :place, din: :"in#{i}",
                                   from: :place, dout: :"out#{i}"
  end

  behavior do
    zeros = ->(width) { lit(0, width: width) }
    now = ->(*names) { names.map { |name| step == Disk.const_get(name) }.reduce(:|) }

    # Three tables in two pages, all of them for 8 orders
    pieces = cat(tables, zeros.(12))
    orders = pieces + 128
    done = pieces + 4096
    of = ->(number) { pieces + cat(zeros.(12), number, zeros.(4)) }
    slot = count[2..0]
    want <= ~now.(:IDLE, :RING)
    mem_at <= case_select(step, {
      NEWEST => orders, ORDER => orders + 4 + cat(zeros.(28), slot[2..1], zeros.(2)),
      HEAD_AT => of.(first), HEAD_NEXT => of.(first) + 12,
      KIND => header, SECTOR => header + 8,
      DATA_AT => of.(piece), DATA_LENGTH => of.(piece) + 8, DATA_NEXT => of.(piece) + 12,
      MOVE => data, STATE_AT => of.(piece), STATE => cat(state_at[31..2], zeros.(2)),
      DONE_WHICH => done + 4 + cat(zeros.(26), slot, zeros.(3)),
      DONE_LENGTH => done + 8 + cat(zeros.(26), slot, zeros.(3))
    }, default: done)

    # What does it write? The data, one byte with 0 for "it's all right",
    # and a line in the table of what has been done
    store <= (now.(:MOVE) & ~writes) | now.(:STATE, :DONE_WHICH, :DONE_LENGTH, :DONE_COUNT)
    mask <= mux(now.(:STATE), lit(1, width: 4) << state_at[1..0], lit(15, width: 4))
    to_mem <= case_select(step, {
      MOVE => from_chip, DONE_WHICH => cat(zeros.(16), first), DONE_LENGTH => total,
      DONE_COUNT => cat((count + 1)[15..0], zeros.(16))
    }, default: zeros.(32))

    from_chip <= cat(out3, out2, out1, out0)
    4.times { |i| send(:"in#{i}") <= from_mem[i * 8 + 7..i * 8] }
    chip_we <= now.(:MOVE) & writes & ok
    irq <= now.(:RING)

    # A program that looks for a disk reads these first.
    dout <= case_select(at, {
      0x000 => lit(0x74726976, width: 32), 0x004 => lit(1, width: 32), 0x008 => lit(2, width: 32),
      0x00c => lit(0x554d4551, width: 32), 0x034 => lit(8, width: 32), 0x040 => cat(zeros.(12), tables),
      0x060 => lit(1, width: 32), 0x070 => cat(zeros.(24), status), 0x100 => lit(2048, width: 32)
    }, default: zeros.(32))
  end

  sequential clock: :clk, reset: :rst, reset_values: KEEPS.transform_values { 0 } do
    now = ->(name) { step == Disk.const_get(name) }
    to = ->(name) { lit(Disk.const_get(name), width: 5) }
    set = ->(where) { we & (at == where) }
    got = ->(name, old, new = from_mem) { mux(now.(name) & ok, new, old) }

    step <= case_select(step, {
      IDLE => mux(called, to.(:NEWEST), step),
      NEWEST => mux(ok, mux(from_mem[31..16] == count, to.(:IDLE), to.(:ORDER)), step),
      MOVE => mux(ok & (left[31..2] == 1), to.(:STATE_AT), step),
      RING => to.(:NEWEST)
    }, default: mux(ok, step + 1, step))
    called <= set.(0x50) | (called & ~now.(:IDLE))
    tables <= mux(set.(0x40), din[19..0], tables)
    status <= mux(set.(0x70), din[7..0], status)
    count <= mux(set.(0x70) & (din == 0), lit(0, width: 16), mux(now.(:RING), count + 1, count))

    first <= got.(:ORDER, first, mux(count[0], from_mem[31..16], from_mem[15..0]))
    header <= got.(:HEAD_AT, header)
    piece <= got.(:HEAD_NEXT, got.(:DATA_NEXT, piece, from_mem[31..16]), from_mem[31..16])
    writes <= got.(:KIND, writes, from_mem[0])
    total <= got.(:DATA_LENGTH, total)
    state_at <= got.(:STATE_AT, state_at)
    place <= got.(:SECTOR, got.(:MOVE, place, (place + 1)[17..0]), cat(from_mem[10..0], lit(0, width: 7)))
    data <= got.(:DATA_AT, got.(:MOVE, data, (data + 4)[31..0]))
    left <= got.(:DATA_LENGTH, got.(:MOVE, left, (left - 4)[31..0]))
  end
end
