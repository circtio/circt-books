require_relative '../../labs/02/16_slow'

source = File.read(File.join(__dir__, '../../labs/02/16_cpu.rb'))
source = source[source.index('class PatientCPU')..].sub('PatientCPU', 'Hasty')
old = /mux\(stuck, sp,\s*(mux\(state == PUSH.*)\)$/
raise 'it has moved' unless source.match?(old)
eval(source.sub(old) { $1 })

# Call the same subroutine twice.
image = fill(0 => [0xc0, 6, 0xc0, 6, 0x2d, 0xf0, 0xa0, 42, 0xd0]).first(256)
_, good = slow_run(PatientCPU.new, image, waiter: Waiter.new)
log, bad = slow_run(Hasty.new, image, waiter: Waiter.new)
raise 'wrong' unless good == 42 && bad == 0 && log.length == 25
puts 'ok'
