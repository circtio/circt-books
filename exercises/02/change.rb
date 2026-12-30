require_relative '../../labs/02/12_cpu'
require_relative '../../labs/02/09_asm'

# Take one of the lab processors, change a few lines, and give it a new name.
def change(file, name, changes)
  source = File.read(File.join(__dir__, '../../labs/02', file))
  source = source[source.index('class CPU')..].sub('class CPU', "class #{name}")
  changes.each do |old, new|
    raise "#{old} is there #{source.scan(old).length} times" if source.scan(old).length != 1

    source = source.sub(old) { new }
  end
  eval(source)
  Object.const_get(name)
end
