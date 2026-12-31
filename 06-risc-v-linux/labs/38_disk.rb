require_relative '35_xv6'

# Block 1 of the disk says where everything is.
MAP = %i[magic size blocks files log_length log files_at free_at]
      .zip(File.binread(File.join(IMAGES, 'xv6_fs.img'), 32, 1024).unpack('L8')).to_h

def what(block)
  case block
  when 1 then 'the map of the disk'
  when MAP[:log] then 'the list of the log'
  when MAP[:log]...MAP[:files_at] then 'the log'
  when MAP[:files_at]...MAP[:free_at] then 'about the files'
  when MAP[:free_at] then 'which blocks are free'
  else 'data'
  end
end

if $PROGRAM_NAME == __FILE__
  p MAP
  computer = xv6
  disk = ->(name) { computer.inside_disk(name) }
  wait_for(computer, '$ ')
  puts "#{disk[:count]} blocks until the shell is there"

  ["wc README\n", "echo hello > new\n", "cat new\n"].each do |line|
    puts "$ #{line}"
    computer.type(line)
    count = disk[:count]
    said = +''
    until said.end_with?("\n$ ")
      computer.go(200)
      said << computer.news if computer.ticks % 50_000 < 200
      next if disk[:count] == count

      # The order is done, and place is behind the last word of the block.
      count = disk[:count]
      block = disk[:place] / 256 - 1
      puts format('  %s block %3d, %s', disk[:writes] == 1 ? 'writes' : 'reads ', block, what(block))
    end
    puts said.sub(line, '').sub("$ ", '')
  end
end
