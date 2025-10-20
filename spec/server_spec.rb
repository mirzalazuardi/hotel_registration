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

end
