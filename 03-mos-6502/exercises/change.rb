require_relative '../labs/10_random'
require_relative '../labs/17_word'
require_relative '../labs/09_decoder'

# Take one of the lab files, change a few pieces of text, and give the
# component a new name.
def change(file, old_name, new_name, changes)
  source = File.read(File.join(__dir__, '../labs', file))
  source = source[source.index("class #{old_name}")..].split('if $PROGRAM_NAME')[0]
  source = source.sub("class #{old_name}", "class #{new_name}")
  changes.each do |old, new|
    raise "#{old} is there #{source.scan(old).length} times" if source.scan(old).length != 1

    source = source.sub(old) { new }
  end
  eval(source)
  Object.const_get(new_name)
end

# Is it still the same as the model, on random programs?
def same?(type, pins = {}, seeds = 20)
  with_simulator(type) do |s|
    seeds.times { |seed| side_by_side(s, MEANING.keys, seed, 300, pins) }
  end
  true
rescue RuntimeError
  false
end
