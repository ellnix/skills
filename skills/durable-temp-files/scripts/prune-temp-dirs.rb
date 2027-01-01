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
  begin
    # `to_s` because an unquoted TOML datetime is not parsed as a string
    expires_at = DateTime.parse(Tomlrb.load_file(file).fetch('expires').to_s)
  rescue StandardError => e
    warn "Skipped #{file}, could not read its expiration date: #{e.message}"
    next
  end

  if expires_at < DateTime.now
    parent_dir = File.expand_path(File.join(file, '..'))
    marker = File.read(file)
    FileUtils.rm_rf(parent_dir)

    # `rm_rf` ignores errors, e.g. from read-only subdirectories
    if File.exist?(parent_dir)
      # Put the marker back, otherwise later runs would not find the leftovers
      File.write(file, marker) unless File.exist?(file)
      warn "Could not fully delete #{parent_dir}, check its permissions"
    else
      pruned << parent_dir
    end
  end
end

puts "Pruned #{pruned.size} agent temporary dirs."
pruned.each do |pruned_dir|
  warn "Successfully pruned: #{pruned_dir}"
end
