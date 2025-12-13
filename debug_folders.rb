#!/usr/bin/ruby
require "./lib/echoes_feeder.rb"
require "json"

ECHOES_FOLDER_ID = "p.3VKWEkDuMeRRR"

puts "Fetching Echoes folder details..."
begin
  folder = AppleMusic::Client.get_folder(ECHOES_FOLDER_ID)
  puts "\n=== Folder Response ==="
  puts JSON.pretty_generate(folder)

  if folder && folder["relationships"]
    puts "\n=== Available Relationships ==="
    puts folder["relationships"].keys.inspect
  end
rescue AppleMusic::Client::ApiError => e
  puts "Error: #{e.message}"
  puts e.inspect
end

puts "\n\n=== Trying to get all library playlists ==="
begin
  result = AppleMusic::Client.get_all_playlists
  puts "Found #{result.length} playlists"

  # Show first few playlists
  result.first(3).each do |playlist|
    puts "\nPlaylist: #{playlist['attributes']['name']}"
    puts "  ID: #{playlist['id']}"
    if playlist['relationships'] && playlist['relationships']['parent']
      puts "  Parent: #{playlist['relationships']['parent'].inspect}"
    end
  end
rescue AppleMusic::Client::ApiError => e
  puts "Error: #{e.message}"
  puts e.inspect
end
