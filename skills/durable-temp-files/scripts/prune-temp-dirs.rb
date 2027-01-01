#!/usr/bin/env ruby

require 'fileutils'
require 'date'

require 'bundler/inline'

gemfile do
  gem 'tomlrb', '>= 3.0'
end

temp_dir = File.join(Dir.home, 'temp')

FileUtils.mkdir_p(temp_dir)

specification_files = Dir.glob("#{temp_dir}/*/.temp_agent_dir.toml")

puts "Found #{specification_files.size} agent temporary dirs."

pruned = []

specification_files.each do |file|
  metadata = Tomlrb::load_file(file)

  expires_at = metadata['expires'] && DateTime.parse(metadata['expires'])

  if expires_at < DateTime.now
    parent_dir = File.expand_path(File.join(file, '..'))
    FileUtils.rm_rf(parent_dir)
    pruned << parent_dir
  end
end

puts "Pruned #{pruned.size} agent temporary dirs."
pruned.each do |pruned_dir|
  warn pruned_dir
end
