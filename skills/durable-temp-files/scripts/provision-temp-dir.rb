#!/usr/bin/env ruby

require 'fileutils'
require 'date'
require 'json'
require 'securerandom'

name = ARGV[0]
days_until_expiration = ARGV[1].to_f

if name == nil
  warn "Expected the first positional argument: `name`"
  exit 10
end

if days_until_expiration == nil || days_until_expiration <= 0
  warn "Expected the second positional argument: `days_until_expiration` to be numeric and greater than 0"
  exit 11
end

safe_name = name.gsub(/[^\w.-]+/, '-')
full_dir_name = "#{SecureRandom.hex(3)}-#{safe_name}"


temp_dir = File.join(Dir.home, 'temp', full_dir_name)

FileUtils.mkdir_p(temp_dir)
FileUtils.chmod(0700, temp_dir)

expiration_timestamp = (DateTime.now + days_until_expiration).iso8601
metadata = JSON.pretty_generate({ expires: expiration_timestamp })

File.write(File.join(temp_dir, '.temp_agent_dir.json'), metadata)

puts "Created temporary directory at #{File.expand_path(temp_dir)}"
puts "Expires on #{expiration_timestamp}"
puts "You may add additional metadata alongside the expiration or edit the expiration date directly in the .temp_agent_dir.json file inside the directory"
puts "No state exists outside of the directory, to prune it early simply delete it"

