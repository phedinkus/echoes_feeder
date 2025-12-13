#!/usr/bin/ruby
require "./lib/echoes_feeder.rb"
require "json"

ECHOES_FOLDER_ID = "p.3VKWEkDuMeRRR"

# Since the API doesn't give us folder children directly, we need to be smarter
# We'll fetch all playlists and track which folders they reference

puts "Mapping folder structure from playlist relationships..."
all_playlists = AppleMusic::Client.get_all_playlists(include_relationships: true)

# Collect all unique folder IDs referenced by playlists
folder_ids = Set.new
all_playlists.each do |playlist|
  if playlist["relationships"] && playlist["relationships"]["parent"] && playlist["relationships"]["parent"]["data"]
    parent_id = playlist["relationships"]["parent"]["data"].first["id"]
    folder_ids.add(parent_id) if parent_id.start_with?("p.")
  end
end

puts "Found #{folder_ids.size} unique folders referenced by playlists"

# Now fetch details for each folder
folders = {}
folder_ids.each do |folder_id|
  begin
    folder = AppleMusic::Client.get_folder(folder_id)
    folders[folder_id] = folder
    puts "  #{folder['attributes']['name']} (#{folder_id})"
  rescue => e
    puts "  Error fetching #{folder_id}: #{e.message}"
  end
end

# Now we need to build a folder hierarchy
# Unfortunately, folders don't return their parent in the basic response
# Let's try with include parameter
puts "\n\nTrying to fetch Echoes folder with children..."
begin
  result = AppleMusic::Client.get("/v1/me/library/playlist-folders/#{ECHOES_FOLDER_ID}", { include: "children" })
  puts JSON.pretty_generate(result)
rescue => e
  puts "Error: #{e.message}"
end
