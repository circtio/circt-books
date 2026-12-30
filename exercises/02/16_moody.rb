require_relative '../../labs/02/16_cpu'
require_relative '../../labs/02/09_asm'

ADD_UP = <<~END
  one   = 2
  total = 3
  left  = 4
  byte  = 5
  page  = 14
  slot  = 15

          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI 0
          STA total
  again:  LDA left
          JZ done
          LDA (page, slot)
          STA byte
          LDA total
          ADD byte
          STA total
          LDA slot         ; move the pointer on
          ADD one
          STA slot
          JNZ same
          LDA page         ; it wrapped, so turn the page
          ADD one
          STA page
  same:   LDA left
          SUB one
          STA left
          JMP again
  done:   HLT
END

# Run a program with a memory that's ready only when it feels like it.
def moody_run(cpu, memory, rng)
  edge(cpu, rst: 1, mem_data_in: 0, mem_ready: 0)
  drive(cpu, clk: 0)
  drive(cpu, rst: 0)
  5000.times do |cycle|
    return cycle if cpu.get_output(:halted) == 1

    address, reading, writing, byte =
      read(cpu, :mem_addr, :mem_read_en, :mem_write_en, :mem_data_out)
    ready = rng.rand(3) == 0 ? 1 : 0
    # Until it's ready, the memory answers with rubbish.
    answer = ready == 1 && reading == 1 ? memory[address] : rng.rand(256)
    drive(cpu, mem_ready: ready, mem_data_in: answer)
    drive(cpu, clk: 1)
    memory[address] = byte if writing == 1 && ready == 1
    drive(cpu, clk: 0)
  end
  raise 'it never stopped'
end

3.times do |seed|
  memory = fill(0 => assemble(ADD_UP), 0x0300 => [0xf8, 0x19, 0x19],
                4 => [3], 14 => [0x03, 0x00])
  copy = memory.dup
  run(CPU.new, copy)
  cpu = PatientCPU.new
  cpu.cache_combinational_behavior!(static_expressions: true)
  cycles = moody_run(cpu, memory, Random.new(seed))
  raise 'different memories' unless memory == copy
  puts "seed #{seed}: #{cycles} cycles, total #{memory[3]}"
end
puts 'ok'
