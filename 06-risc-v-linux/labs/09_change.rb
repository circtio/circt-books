# As in Volume 4: take a component from one of our files, change a few
# pieces of its text, and give it a new name.
def change(file, old_name, new_name, changes)
  text = File.read("#{__dir__}/#{file}")
  text = text[/^class #{old_name} .*?^end$/m]
             .sub("class #{old_name}", "class #{new_name}")
  changes.each do |old, new|
    count = text.scan(old).length
    raise "#{old.inspect} is there #{count} times" unless count == 1

    text = text.sub(old) { new }
  end
  eval(text)
  Object.const_get(new_name)
end
