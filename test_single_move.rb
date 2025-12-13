#!/usr/bin/ruby
require "./lib/echoes_feeder.rb"
require "json"

ECHOES_FOLDER_ID = "p.3VKWEkDuMeRRR"

puts "Fetching playlists..."
all_playlists = AppleMusic::Client.get_all_playlists(include_relationships: true)

# Find one Echoes playlist
test_playlist = all_playlists.find { |p| p["attributes"]["name"].match?(/\d{4}.*Echoes/) }

if test_playlist.nil?
  puts "No Echoes playlist found"
  exit
end

name = test_playlist["attributes"]["name"]
playlist_id = test_playlist["id"]

puts "\n=== Test Playlist ==="
puts "Name: #{name}"
puts "ID: #{playlist_id}"
puts "Current parent: #{test_playlist['relationships']['parent']['data'].first['id'] rescue 'none'}"

# Parse the date
puts "\n=== Parsing Date ==="
date = nil

# Format 1: "2023-04-07 ..." (YYYY-MM-DD)
if name.match(/^(\d{4})-(\d{2})-(\d{2})/)
  puts "Matched format 1: YYYY-MM-DD"
  puts "  Match: #{$&}"
  date = Date.parse($&)
# Format 2: "Friday, Apr 7, 2023 – Echoes..."
elsif name.match(/([A-Z][a-z]+),\s+([A-Z][a-z]+)\s+(\d{1,2}),\s+(\d{4})/)
  puts "Matched format 2: Day, Mon D, YYYY"
  puts "  Day: #{$1}"
  puts "  Month: #{$2}"
  puts "  Day of month: #{$3}"
  puts "  Year: #{$4}"
  date = Date.parse("#{$2} #{$3}, #{$4}")
end

unless date
  puts "ERROR: Could not parse date from name"
  exit
end

year = date.year.to_s
month = date.strftime("%m - %B")

puts "\nParsed date: #{date}"
puts "Year: #{year}"
puts "Month: #{month}"

puts "\n=== Creating Folder Structure ==="

# Create year folder
puts "Creating year folder '#{year}' under Echoes..."
begin
  year_folder = AppleMusic::Client.create_folder(ECHOES_FOLDER_ID, year)
  year_folder_id = year_folder["id"]
  puts "  Created year folder: #{year_folder_id}"
rescue AppleMusic::Client::ApiError => e
  puts "  Error creating year folder: #{e.inspect}"
  exit
end

# Create month folder
puts "Creating month folder '#{month}' under #{year}..."
begin
  month_folder = AppleMusic::Client.create_folder(year_folder_id, month)
  month_folder_id = month_folder["id"]
  puts "  Created month folder: #{month_folder_id}"
rescue AppleMusic::Client::ApiError => e
  puts "  Error creating month folder: #{e.inspect}"
  exit
end

puts "\n=== Moving Playlist ==="
puts "Moving '#{name}' to #{month_folder_id}..."

begin
  result = AppleMusic::Client.move_playlist(playlist_id, month_folder_id)
  puts "Move result: #{result.inspect}"
  puts "\n✓ SUCCESS! Check your Apple Music app."
rescue AppleMusic::Client::ApiError => e
  puts "✗ API Error: #{e.inspect}"
rescue => e
  puts "✗ Error: #{e.class}: #{e.message}"
  puts e.backtrace.first(5)
end
