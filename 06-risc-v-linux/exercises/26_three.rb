require_relative '../labs/21_desk'
require_relative '../labs/25_board'
require_relative '../labs/10_c'

from = %w[start.S switch.S serial.c tools.c divide.c]
bytes = program('../../exercises/26_three', march: 'rv32im_zicsr', from: from)
computer = Computer.new(Board, {0x8000_0000 => bytes}).run
puts text = computer.go(5000).news
puts text.chars.chunk_while { |a, b| (a =~ /\d/) == (b =~ /\d/) && (a == 'a') == (b == 'a') }.map(&:length).join(' ')
