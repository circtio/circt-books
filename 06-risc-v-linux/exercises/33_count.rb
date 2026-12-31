require_relative '../labs/35_xv6'

# Every instruction in the Linux kernel, one in each line: the address,
# the number and the name. A short one has a number with four digits.
short = Hash.new(0)
long = 0
File.foreach(File.join(IMAGES, 'linux_kernel.asm')) do |line|
  next unless line =~ /^[0-9a-f]{8}:\s+([0-9a-f]{4}|[0-9a-f]{8})\s+(\S+)/

  $1.length == 4 ? short[$2] += 1 : long += 1
end
all = short.values.sum + long
puts "#{all} instructions, #{short.values.sum} of them short: #{(100.0 * short.values.sum / all).round(1)}%"
puts "#{(2 * short.values.sum + 4 * long) / 1024} KB. Without short ones it would be #{4 * all / 1024} KB."
puts short.max_by(8) { |_, n| n }.map { |name, n| "#{name} #{n}" }.join('  ')
