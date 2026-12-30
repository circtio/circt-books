# The board of Chapter 17, with the new cartridge in it
require_relative '18_cartridge'
$LOADED_FEATURES << "#{__dir__}/17_cartridge.rb"
require_relative '17_board'
