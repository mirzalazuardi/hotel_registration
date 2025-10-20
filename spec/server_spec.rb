# frozen_string_literal: true

require 'spec_helper'
require 'hotel_registration/server'

RSpec.describe 'Hotel Registration API' do
  include Rack::Test::Methods

  def app
    HotelRegistration::Server
  end

  describe 'POST /hotel' do
    it 'creates hotel with specified rooms' do
      post '/hotel', { rooms: 5 }.to_json, { 'CONTENT_TYPE' => 'application/json' }

      expect(last_response).to be_ok
      expect(JSON.parse(last_response.body)).to eq({ 'message' => 'Created a hotel registration system with 5 rooms', 'rooms' => 5 })
    end
  end

  describe 'POST /checkin' do
    before do
      post '/hotel', { rooms: 3 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
    end

    it 'allocates room for guest' do
      post '/checkin', { name: 'Alice', district: 'District A' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }

      expect(last_response).to be_ok
      expect(JSON.parse(last_response.body)).to eq({ 'message' => 'Allocated room number: 1', 'room_number' => 1 })
    end

    it 'returns error when hotel full' do
      3.times do |i|
        post '/checkin', { name: "Guest#{i}", district: 'District A' }.to_json,
             { 'CONTENT_TYPE' => 'application/json' }
      end

      post '/checkin', { name: 'Charlie', district: 'District C' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }

      expect(last_response).to be_ok
      expect(JSON.parse(last_response.body)).to eq({ 'error' => 'Hotel full' })
    end
  end

  describe 'POST /checkout' do
    before do
      post '/hotel', { rooms: 3 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
    end

    it 'frees the room' do
      post '/checkin', { name: 'Alice', district: 'District A' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }
      post '/checkout', { room_number: 1 }.to_json, { 'CONTENT_TYPE' => 'application/json' }

      expect(last_response).to be_ok
      expect(JSON.parse(last_response.body)).to eq({ 'message' => 'Room number 1 is available' })
    end
  end

  describe 'GET /status' do
    before do
      post '/hotel', { rooms: 3 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
    end

    it 'returns occupied rooms' do
      post '/checkin', { name: 'Alice', district: 'District A' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }
      post '/checkin', { name: 'Bob', district: 'District B' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }

      get '/status'

      expect(last_response).to be_ok
      expect(JSON.parse(last_response.body)).to eq({
                                                      'rooms' => [
                                                        { 'room_number' => 1, 'guest_name' => 'Alice',
                                                          'district' => 'District A' },
                                                        { 'room_number' => 2, 'guest_name' => 'Bob',
                                                          'district' => 'District B' }
                                                      ]
                                                    })
    end
  end

  describe 'GET /guests/district/:district' do
    before do
      post '/hotel', { rooms: 5 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
    end

    it 'returns guests from specified district' do
      post '/checkin', { name: 'Alice', district: 'District A' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }
      post '/checkin', { name: 'Bob', district: 'District A' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }
      post '/checkin', { name: 'Charlie', district: 'District B' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }

      get '/guests/district/District%20A'

      expect(last_response).to be_ok
      expect(JSON.parse(last_response.body)).to eq({ 'guests' => %w[Alice Bob] })
    end
  end

  describe 'GET /rooms/district/:district' do
    before do
      post '/hotel', { rooms: 5 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
    end

    it 'returns room numbers for specified district' do
      post '/checkin', { name: 'Alice', district: 'District A' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }
      post '/checkin', { name: 'Bob', district: 'District B' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }
      post '/checkin', { name: 'Charlie', district: 'District A' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }

      get '/rooms/district/District%20A'

      expect(last_response).to be_ok
      expect(JSON.parse(last_response.body)).to eq({ 'rooms' => [1, 3] })
    end
  end

  describe 'GET /guest/:name/room' do
    before do
      post '/hotel', { rooms: 5 }.to_json, { 'CONTENT_TYPE' => 'application/json' }
    end

    it 'returns room number for checked-in guest' do
      post '/checkin', { name: 'Alice', district: 'District A' }.to_json,
           { 'CONTENT_TYPE' => 'application/json' }

      get '/guest/Alice/room'

      expect(last_response).to be_ok
      expect(JSON.parse(last_response.body)).to eq({ 'room_number' => 1 })
    end

    it 'returns error for non-existent guest' do
      get '/guest/NonExistent/room'

      expect(last_response).to be_ok
      expect(JSON.parse(last_response.body)).to eq({ 'error' => 'Not found' })
    end
  end
end
