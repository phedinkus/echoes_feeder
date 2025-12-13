#!/usr/bin/ruby
require "./lib/echoes_feeder.rb"

# Test moving one playlist
all_playlists = AppleMusic::Client.get_all_playlists(include_relationships: true)
test_playlist = all_playlists.find { |p| p["attributes"]["name"].include?("Echoes") }

if test_playlist
  puts "Testing with: #{test_playlist['attributes']['name']}"
  puts "Current parent: #{test_playlist['relationships']['parent']['data'].first['id'] rescue 'none'}"

  # Try to find an existing 2023 folder
  puts "\nLooking for existing 2023 folder..."

  # Let's just manually specify one of the folder IDs you mentioned were created
  puts "\nPlease check your Apple Music and provide a folder ID of one of the '2023' folders"
  puts "Or we can create a test folder first"
end
