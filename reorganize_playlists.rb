#!/usr/bin/ruby
require "./lib/echoes_feeder.rb"
require "debug"

class PlaylistReorganizer
  ECHOES_FOLDER_ID = "p.3VKWEkDuMeRRR"

  def reorganize!
    puts "Fetching all library playlists..."
    all_playlists = AppleMusic::Client.get_all_playlists

    # Filter for Echoes playlists (those with YYYY-MM-DD prefix in the name)
    echoes_playlists = all_playlists.select do |playlist|
      name = playlist["attributes"]["name"]
      # Match playlists with date prefix like "2023-04-07" or "Friday, Apr 7, 2023"
      name.match?(/^\d{4}-\d{2}-\d{2}/) || name.match?(/\d{4}.*Echoes/)
    end

    puts "Found #{echoes_playlists.length} Echoes playlists to organize"
debugger
    # echoes_playlists.each do |playlist|
    #   organize_playlist(playlist)
    # end

    puts "\nReorganization complete!"
  end

  private

  def organize_playlist(playlist)
    name = playlist["attributes"]["name"]
    playlist_id = playlist["id"]

    # Extract date from name - try different formats
    date = nil

    # Format 1: "2023-04-07 ..." (YYYY-MM-DD)
    if name.match(/^(\d{4})-(\d{2})-(\d{2})/)
      date = Date.parse($&)
    # Format 2: "Friday, Apr 7, 2023 – Echoes..."
    elsif name.match(/([A-Z][a-z]+),\s+([A-Z][a-z]+)\s+(\d{1,2}),\s+(\d{4})/)
      begin
        date = Date.parse("#{$2} #{$3}, #{$4}")
      rescue ArgumentError
        # Failed to parse
      end
    end

    unless date
      puts "Skipping #{name} - couldn't parse date"
      return
    end

    year = date.year.to_s
    month = date.strftime("%m - %B") # "01 - January"

    puts "Processing: #{name}"
    puts "  -> Echoes/#{year}/#{month}"

    begin
      # Get or create year folder
      year_folder_id = get_or_create_folder(ECHOES_FOLDER_ID, year)
      puts "    Year folder ID: #{year_folder_id}"

      # Get or create month folder
      month_folder_id = get_or_create_folder(year_folder_id, month)
      puts "    Month folder ID: #{month_folder_id}"

      # Move playlist to month folder
      puts "    Moving playlist..."
      result = AppleMusic::Client.move_playlist(playlist_id, month_folder_id)
      puts "    Move result: #{result.inspect}"
      puts "  ✓ Moved successfully"
    rescue AppleMusic::Client::ApiError => e
      puts "  ✗ API Error: #{e.inspect}"
    rescue => e
      puts "  ✗ Error: #{e.class}: #{e.message}"
      puts e.backtrace.first(5)
    end
  end

  def get_or_create_folder(parent_id, folder_name)
    @folder_cache ||= {}
    cache_key = "#{parent_id}::#{folder_name}"

    return @folder_cache[cache_key] if @folder_cache[cache_key]

    # Get parent folder with children to find existing folder
    begin
      parent_folder = AppleMusic::Client.get_folder(parent_id, include_children: true)

      if parent_folder && parent_folder["relationships"] && parent_folder["relationships"]["children"]
        children = parent_folder["relationships"]["children"]["data"]

        # Look for existing folder with matching name
        existing_folder = children.find do |child|
          child["type"] == "library-playlist-folders" &&
          child["attributes"]["name"] == folder_name
        end

        if existing_folder
          puts "  Found existing folder: #{folder_name} (#{existing_folder['id']})"
          @folder_cache[cache_key] = existing_folder["id"]
          return existing_folder["id"]
        end
      end
    rescue AppleMusic::Client::ApiError => e
      puts "  Note: Could not fetch parent folder: #{e.message}"
    end

    # Create new folder if not found
    puts "  Creating folder: #{folder_name}"
    folder = AppleMusic::Client.create_folder(parent_id, folder_name)
    @folder_cache[cache_key] = folder["id"]
    folder["id"]
  end
end

# Run the reorganization
PlaylistReorganizer.new.reorganize!
