require_relative '05_ram'
require_relative '05_connect'
# For 64 branches: the rest of the address, where it goes, how sure
ram :BranchCells, 64, 58, readers: 2

# Fetches instructions, and guesses where the program goes on
class Fetch < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  input :start, width: 32
  input :go                      # D takes what we have
  input :turn                    # we've been on the wrong path
  input :turn_to, width: 32
  # The memory
  output :look, width: 32
  output :addr, width: 32
  input :word, width: 32
  input :ok
  input :bad
  # For D
  output :ready
  output :pc, width: 32
  output :inst, width: 32
  output :guess, width: 32
  output :spoiled
  # What a branch has really done
  input :learn
  input :learn_pc, width: 32
  input :learn_to, width: 32
  input :learn_taken

  wires started: 1, next_pc: 32, used: 64
  wires slot: 6, learn_slot: 6, entry: 58, old: 58, writes: 1, new_entry: 58
  connect :branches, BranchCells, clk: :clk, we: :writes, to: :learn_slot, din: :new_entry,
                                  from: :slot, dout: :entry, from2: :learn_slot, dout2: :old

  behavior do
    addr <= pc
    inst <= word
    ready <= started & (ok | bad)
    spoiled <= bad

    # Have we seen a branch here? Then where did it go?
    slot <= pc[7..2]
    known = (used >> slot)[0] & (entry[57..34] == pc[31..8])
    jumps = local(:jumps, known & entry[1], width: 1)
    guess <= mux(jumps, entry[33..2], pc + 4)
    next_pc <= mux(started, mux(turn, turn_to, mux(go & ready, guess, pc)), start)
    look <= next_pc

    # Learn: count up if it jumped, down if it didn't, between 0 and 3.
    learn_slot <= learn_pc[7..2]
    name = learn_pc[31..8]
    mine = (used >> learn_slot)[0] & (old[57..34] == name)
    sure = old[1..0]
    up = mux(sure == 3, sure, (sure + 1)[1..0])
    down = mux(sure == 0, sure, (sure - 1)[1..0])
    # A branch gets a place in the table when it jumps for the first time.
    writes <= learn & (mine | learn_taken)
    new_entry <= cat(name, mux(learn_taken, learn_to, old[33..2]),
                     mux(mine, mux(learn_taken, up, down), lit(2, width: 2)))
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    started: 0, pc: 0, used: 0
  } do
    started <= lit(1, width: 1)
    pc <= next_pc
    used <= used | (cat(lit(0, width: 63), writes) << learn_slot)
  end
end
