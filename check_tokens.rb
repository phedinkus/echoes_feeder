#!/usr/bin/ruby
require "./lib/echoes_feeder.rb"

client = AppleMusic::Client.new

puts "Developer token: #{client.authentication_token[0..50]}..." if client.authentication_token
puts "Music user token: #{client.music_user_token[0..50]}..." if client.music_user_token
puts "Music user token nil?: #{client.music_user_token.nil?}"
