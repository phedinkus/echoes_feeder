#!/usr/bin/ruby
require "./lib/echoes_feeder.rb"
require "json"

puts "Checking the playlist that was supposedly moved..."

# Get all playlists with parent info
all_playlists = AppleMusic::Client.get_all_playlists(include_relationships: true)

# Find one Echoes playlist
test_playlist = all_playlists.find { |p| p["attributes"]["name"].match?(/Apr.*2023.*Echoes/) }

if test_playlist
  puts "\nPlaylist: #{test_playlist['attributes']['name']}"
  puts "ID: #{test_playlist['id']}"

  if test_playlist['relationships'] && test_playlist['relationships']['parent']
    parent_data = test_playlist['relationships']['parent']['data'].first
    puts "Parent ID: #{parent_data['id']}"
    puts "Parent Type: #{parent_data['type']}"

    # Get parent folder details
    if parent_data['type'] == 'library-playlist-folders'
      begin
        parent_folder = AppleMusic::Client.get_folder(parent_data['id'])
        puts "Parent Name: #{parent_folder['attributes']['name']}"
      rescue => e
        puts "Could not fetch parent: #{e.message}"
      end
    end
  else
    puts "No parent relationship found!"
  end

  puts "\n=== Full playlist data ==="
  puts JSON.pretty_generate(test_playlist)
end
