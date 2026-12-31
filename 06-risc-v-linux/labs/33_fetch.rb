require_relative '05_ram'
require_relative '05_connect'
# For 64 branches: the rest of the address, where it goes, how sure
ram :BranchCells, 64, 59, readers: 2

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
  output :bad_at, width: 32
  output :short
  # What a branch has really done
  input :learn
  input :learn_pc, width: 32
  input :learn_to, width: 32
  input :learn_taken

  wires started: 1, next_pc: 32, used: 64
  wires slot: 6, learn_slot: 6, entry: 59, old: 59, writes: 1, new_entry: 59
  wires at: 30, next_at: 30, half: 16, has_half: 1, next_has_half: 1, only_half: 1
  connect :branches, BranchCells, clk: :clk, we: :writes, to: :learn_slot, din: :new_entry,
                                  from: :slot, dout: :entry, from2: :learn_slot, dout2: :old

  behavior do
    # Where does the instruction begin? If it begins in the upper half of
    # a word, that half may be here already.
    upper = pc[1]
    kept = local(:kept, upper & has_half, width: 1)
    first = local(:first, mux(upper, mux(has_half, half, word[31..16]), word[15..0]), width: 16)
    short <= (first[1..0] != 3)
    inst <= mux(upper, cat(word[15..0], first), word)
    addr <= cat(at, lit(0, width: 2))
    # A short one that's here doesn't need the memory. A long one that
    # begins in the upper half needs two words.
    alone = local(:alone, kept & short, width: 1)
    ready <= started & (alone | bad | (ok & (~upper | has_half | short)))
    only_half <= upper & ~has_half & ok & ~short
    spoiled <= bad & ~alone
    bad_at <= mux(kept, cat(at, lit(0, width: 2)), pc)

    # Have we seen a branch here? Then where did it go?
    slot <= pc[6..1]
    known = (used >> slot)[0] & (entry[58..34] == pc[31..7])
    jumps = local(:jumps, known & entry[1], width: 1)
    after = local(:after, pc + mux(short, lit(2, width: 32), lit(4, width: 32)), width: 32)
    guess <= mux(jumps, entry[33..2], after)
    moves = go & ready
    next_pc <= mux(started, mux(turn, turn_to, mux(moves, guess, pc)), start)

    # Which word next? After a jump, the one where we land. Otherwise the
    # next one, as soon as nothing in this one is needed any more.
    lands = ~started | turn | (moves & jumps)
    next_at <= mux(lands, next_pc[31..2],
               mux((moves & ~alone) | only_half, at + 1, at))
    next_has_half <= ~lands & mux(moves, after[1], has_half | only_half)
    look <= cat(next_at, lit(0, width: 2))

    # Learn: count up if it jumped, down if it didn't, between 0 and 3.
    learn_slot <= learn_pc[6..1]
    name = learn_pc[31..7]
    mine = (used >> learn_slot)[0] & (old[58..34] == name)
    sure = old[1..0]
    up = mux(sure == 3, sure, (sure + 1)[1..0])
    down = mux(sure == 0, sure, (sure - 1)[1..0])
    # A branch gets a place in the table when it jumps for the first time.
    writes <= learn & (mine | learn_taken)
    new_entry <= cat(name, mux(learn_taken, learn_to, old[33..2]),
                     mux(mine, mux(learn_taken, up, down), lit(2, width: 2)))
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    started: 0, pc: 0, used: 0, at: 0, half: 0, has_half: 0
  } do
    started <= lit(1, width: 1)
    pc <= next_pc
    used <= used | (cat(lit(0, width: 63), writes) << learn_slot)
    at <= next_at
    has_half <= next_has_half
    half <= mux((go & ready) | only_half, word[31..16], half)
  end
end
