require_relative '../labs/36_watch'

# When a ret is in X, we note what F has guessed. The next instruction
# that's done shows where it really went.
computer = xv6
wait_for(computer, '$ ')
computer.type("ls\n")
computer.go(1_000_000)
guess = {}
last = nil
all = rets = wrong = 0
began = computer.ticks
400_000.times do
  if computer.look(:done) == 1
    pc = computer.look(:done_pc)
    all += 1
    if last
      rets += 1
      wrong += 1 if guess[last] != pc
    end
    last = guess.key?(pc) ? pc : nil
  end
  guess[computer.inside(:x_pc)] = computer.inside(:x_guess) if computer.inside(:x_inst) == 0x0000_8067
  computer.tick
end
ticks = computer.ticks - began
puts "#{all} instructions in #{ticks} ticks, #{rets} rets, #{wrong} guessed wrong"
