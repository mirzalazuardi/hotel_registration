# frozen_string_literal: true

require 'sinatra/base'
require 'json'
require_relative 'hotel'

module HotelRegistration
  class Server < Sinatra::Base
    set :port, 8080
    set :bind, '0.0.0.0'

    configure :test do
      set :protection, false
    end

    before do
      content_type :json
    end

    post '/hotel' do
      data = JSON.parse(request.body.read)
      rooms = data['rooms']
      hotel.create_hotel(rooms)
      { message: "Created a hotel registration system with #{rooms} rooms", rooms: rooms }.to_json
    end


    private

    def hotel
      settings.hotel
    end

    def self.hotel
      @hotel ||= Hotel.new
    end

    run! if app_file == $PROGRAM_NAME
  end
end
