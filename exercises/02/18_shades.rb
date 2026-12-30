require_relative '../../labs/02/18_picture'

SHADES = ' .:-=+*xoXO#@'
rows = YS.map { |cy| XS.map { |cx| SHADES[hops(cx, cy)] }.join }
puts rows
raise 'wrong size' unless rows.length == 24 && rows.all? { |row| row.length == 80 }
puts 'ok'
