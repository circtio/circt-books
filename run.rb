# Run this from the pinned circt-workspace root with Ruby 3.3.
# Every exercise starts in a separate process and uses its own printed command.
require 'shellwords'

help = <<~HELP
  Usage from the workspace root
    ruby ../circt-books/run.rb 01 --list
    ruby ../circt-books/run.rb 01 trace_42.rb
    ruby ../circt-books/run.rb 01 --core
    ruby ../circt-books/run.rb 01 --all
  Use --core to skip optional local media tests. The --all flag includes them.
  Choose a volume from 01 to 06. Use --list before a large run.
  To save a waveform use
    VCD=1 ruby ../circt-books/run.rb 01 trace_42.rb > logic.vcd
HELP
if ARGV.empty? || ARGV == ['--help']
  puts help
  exit
end
volume, task = ARGV
abort help unless ARGV.length == 2 && volume.match?(/\A0[1-6]\z/)
dir = Dir[File.join(__dir__, "#{volume}-*", 'labs')].first
entries = {}
File.foreach(File.join(dir, 'commands.tsv'), chomp: true) do |line|
  next if line.empty? || line.start_with?('#')
  file, command, notes = line.split("\t", 3)
  abort 'Unexpected lab filename' unless file.match?(/\A[A-Za-z0-9_.-]+\.rb\z/)
  abort 'Duplicate lab' if entries.key?(file)
  env = { 'RHDL_MINIMAL_RUNTIME' => nil }
  words = Shellwords.split(command)
  if words.first == 'RHDL_MINIMAL_RUNTIME=1'
    env['RHDL_MINIMAL_RUNTIME'] = '1'
    words.shift
  end
  abort "Invalid path for #{file}" unless words.count("BOOK/#{file}") == 1
  abort "Unknown command for #{file}" unless words.first == 'ruby' ||
                                            words[0, 3] == %w[bundle exec ruby]
  words[words.index("BOOK/#{file}")] = File.join(dir, file)
  entries[file] = [env, words, notes]
end
if task == '--list'
  entries.each do |file, (env, words, notes)|
    prefix = env['RHDL_MINIMAL_RUNTIME'] ? 'RHDL_MINIMAL_RUNTIME=1 ' : ''
    puts prefix + Shellwords.join(words)
    puts "    #{notes}" if notes && !notes.empty?
  end
  exit
end
batch = %w[--all --core].include?(task)
abort help unless batch || entries.key?(task)
unless File.file?('packages/circt-workspace/verify.rb') && File.file?('Gemfile')
  abort 'Start in the root of the pinned circt-workspace checkout.'
end
if task != 'trace_42.rb' && ENV['VCD'] == '1'
  abort 'Run trace_42.rb alone to export a VCD.'
end
files = batch ? entries.keys : [task]
if task == '--core'
  files = files.reject { |f| entries[f][2].to_s.start_with?('Optional.') }
end
files.each_with_index do |file, j|
  env, words, _ = entries.fetch(file)
  warn "[#{j + 1}/#{files.length}] #{volume}/#{file}" if batch
  ok = system(env, *words)
  abort "Lab failed in volume #{volume} at #{file}" unless ok
end
