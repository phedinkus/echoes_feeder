#!/usr/bin/ruby
require "./lib/echoes_feeder.rb"
require "json"

# First, let's see what we have
ECHOES_FOLDER_ID = "p.3VKWEkDuMeRRR"

puts "This script will help you identify duplicate folders."
puts "You'll need to manually delete duplicates in Apple Music."
puts "\nScanning for folders in your Echoes folder..."
puts "Note: The API doesn't provide a direct way to list folders,"
puts "so we'll infer folder structure from playlist parent relationships.\n\n"

all_playlists = AppleMusic::Client.get_all_playlists(include_relationships: true)

# Group playlists by their parent folder
parent_groups = all_playlists.group_by do |p|
  if p["relationships"] && p["relationships"]["parent"] && p["relationships"]["parent"]["data"]
    p["relationships"]["parent"]["data"].first["id"] rescue nil
  end
end

echoes_children = parent_groups.keys.select { |k| k && k.start_with?("p.") }

puts "Found #{echoes_children.length} unique parent folders for playlists"
puts "\nPlaylists grouped by parent folder:"

echoes_children.each do |parent_id|
  next if parent_id == "p.playlistsroot"

  begin
    folder = AppleMusic::Client.get_folder(parent_id)
    puts "\n#{folder['attributes']['name']} (#{parent_id})"
    puts "  Contains #{parent_groups[parent_id].length} playlists"
    parent_groups[parent_id].first(3).each do |pl|
      puts "    - #{pl['attributes']['name']}"
    end
  rescue
    puts "\nUnknown folder (#{parent_id})"
    puts "  Contains #{parent_groups[parent_id].length} playlists"
  end
end
