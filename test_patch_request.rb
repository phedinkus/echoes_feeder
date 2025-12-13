#!/usr/bin/ruby
require "./lib/echoes_feeder.rb"
require "json"

ECHOES_FOLDER_ID = "p.3VKWEkDuMeRRR"

puts "Getting test playlist..."
all_playlists = AppleMusic::Client.get_all_playlists(include_relationships: true)
test_playlist = all_playlists.find { |p| p["attributes"]["name"].match?(/Apr.*7.*2023/) }

puts "Playlist: #{test_playlist['attributes']['name']}"
puts "ID: #{test_playlist['id']}"

# Create a test folder
puts "\nCreating test folder..."
test_folder = AppleMusic::Client.create_folder(ECHOES_FOLDER_ID, "TEST_MOVE_#{Time.now.to_i}")
test_folder_id = test_folder["id"]
puts "Test folder ID: #{test_folder_id}"

# Try different PATCH body formats
puts "\n=== Trying PATCH with current format ==="
puts "Body:"
body = {
  relationships: {
    parent: { data: [{ id: test_folder_id, type: "library-playlist-folders" }] }
  }
}
puts JSON.pretty_generate(body)

begin
  result = AppleMusic::Client.patch("/v1/me/library/playlists/#{test_playlist['id']}", body)
  puts "Result: #{result.inspect}"
rescue => e
  puts "Error: #{e.message}"
end

# Verify if it moved
puts "\nVerifying..."
sleep 1
updated = AppleMusic::Client.get_all_playlists(include_relationships: true).find { |p| p['id'] == test_playlist['id'] }
parent_id = updated['relationships']['parent']['data'].first['id'] rescue nil
puts "Current parent: #{parent_id}"
puts "Expected parent: #{test_folder_id}"
puts "Moved? #{parent_id == test_folder_id}"
