#!/usr/bin/ruby
# Coded by Joe Marrero <manvscode@gmail.com>
require 'net/http'
require 'json'
require 'set'

def fetch(url)
	uri = URI(url);
	response = Net::HTTP.get_response(uri)
	result = nil

	case response
		when Net::HTTPSuccess then
			result = response.body
		when Net::HTTPRedirection then
			new_url = response['location']
			result = fetch(new_url)
	end

	return result
end


class YouTubeVideo
	attr_accessor :id
	attr_accessor :title
	attr_accessor :url
	attr_accessor :view_count
	attr_accessor :favoriteCount

	def initialize(id, title, url, view_count, favorite_count)
		@id = id
		@title = title
		@url = url
		@view_count = view_count
		@favorite_count = favorite_count
	end

	def <=>(video)
		if @view_count < video.view_count
			return -1
		elsif @view_count == video.view_count
			return 0
		elsif @view_count > video.view_count
			return 1
		end
	end

end


def main()
	urls = [
		'http://gdata.youtube.com/feeds/api/standardfeeds/most_popular?v=2&alt=json',
		'http://jon.endpoint.com/youtube-popular-20121222.json',
	]

	json = nil
	for url in urls
		json = fetch(url)
		if json != nil
			break
		end
	end

	collection = []
	if json != nil
		data = JSON.parse(json)

		#puts data.inspect

		data['feed']['entry'].each do |entry|
			video = YouTubeVideo.new(entry['id']['$t'],
									 entry['title']['$t'],
									 entry['content']['src'],
									 entry['yt$statistics']['viewCount'].to_i,
									 entry['yt$statistics']['favoriteCount'].to_i)
			collection.push(video)
		end


		if collection.length > 0
			# sort in descending order
			collection.sort!{ |l,r| r <=> l }

			collection.each do |video|
				print "#{video.view_count} #{video.title}\n"
			end
			#video = collection[0]
			#print "Based on view count, the most popular YouTube video is:\n\n"
			#print "        #{video.title}\n\n"
			#print "It was viewed #{video.view_count} times.\n"
		else
			print "Feed was empty.\n"
		end
	else
		print "Failed to retrieve most popular videos.\n"
	end
end

main
