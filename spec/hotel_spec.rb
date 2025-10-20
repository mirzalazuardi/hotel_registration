# frozen_string_literal: true

require 'spec_helper'
require 'hotel_registration/hotel'

RSpec.describe HotelRegistration::Hotel do
  describe '#create_hotel' do
    it 'initializes rooms with nil values' do
      hotel = described_class.new
      hotel.create_hotel(5)

      expect(hotel.rooms.size).to eq(5)
      expect(hotel.rooms).to all(be_nil)
    end
  end
end
