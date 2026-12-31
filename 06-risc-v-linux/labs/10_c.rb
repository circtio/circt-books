require 'tmpdir'

PROGRAMS = File.join(__dir__, 'programs')
FLAGS = %w[--target=riscv32-unknown-elf -mabi=ilp32 -mcmodel=medany -O2
           -ffreestanding -fno-builtin -nostdlib -ffunction-sections]

# The bytes of a program. If it has been translated before, they're in a
# file that ends in .bin. Delete the file, and it's translated again.
# What comes after a - in the name only tells several versions apart.
def program(name, *flags, march: 'rv32i', from: %w[start.S paper.c tools.c divide.c], map: 'table.ld')
  file = File.join(PROGRAMS, "#{name}-#{march[/rv32[a-z]+/]}.bin")
  translate(name, from, flags, march, map, file) unless File.exist?(file)
  File.binread(file).bytes
end

def translate_to(folder, name, from, flags, march, map)
  sources = ["#{name[/[^-]+/]}.c", *from].map { |source| File.join(PROGRAMS, source) }
  parts = sources.map do |source|
    part = File.join(folder, "#{File.basename(source)}.o")
    call('clang', *FLAGS, *flags, "-I#{PROGRAMS}", "-march=#{march}", '-c', source, '-o', part)
    part
  end
  call('ld.lld', '--gc-sections', '--discard-locals', '-T', File.join(PROGRAMS, map), *parts, '-o', File.join(folder, 'whole'))
  File.join(folder, 'whole')
end

def translate(name, from, flags, march, map, file)
  Dir.mktmpdir do |folder|
    whole = translate_to(folder, name, from, flags, march, map)
    call('llvm-objcopy', '-O', 'binary', whole, file)
  end
end

def call(*words) = system(*words) || raise("#{words[0]} didn't work")

# What has the compiler made of it? One function, as text
def listing(name, function, *flags, march: 'rv32i', from: %w[start.S paper.c tools.c divide.c], map: 'table.ld')
  Dir.mktmpdir do |folder|
    whole = translate_to(folder, name, from, flags, march, map)
    `llvm-objdump -d --no-show-raw-insn --disassemble-symbols=#{function} #{whole}`
      .lines.drop_while { |line| !line.include?('>:') }.join
  end
end
