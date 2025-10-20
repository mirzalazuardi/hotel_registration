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

    post '/checkin' do
      data = JSON.parse(request.body.read)
      room = hotel.check_in(data['name'], data['district'])
      { message: "Allocated room number: #{room}", room_number: room }.to_json
    rescue HotelFullError
      { error: 'Hotel full' }.to_json
    end

    post '/checkout' do
      data = JSON.parse(request.body.read)
      room_number = data['room_number']
      hotel.checkout(room_number)
      { message: "Room number #{room_number} is available" }.to_json
    end

    get '/status' do
      hotel.status.to_json
    end

    get '/guests/district/:district' do
      district = params[:district]
      { guests: hotel.guests_by_district(district) }.to_json
    end

    get '/rooms/district/:district' do
      district = params[:district]
      { rooms: hotel.rooms_by_district(district) }.to_json
    end

    get '/guest/:name/room' do
      name = params[:name]
      room = hotel.find_guest_room(name)
      if room
        { room_number: room }.to_json
      else
        { error: 'Not found' }.to_json
      end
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
