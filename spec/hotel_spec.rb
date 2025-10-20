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

  describe '#check_in' do
    it 'assigns guest to first available room' do
      hotel = described_class.new
      hotel.create_hotel(3)

      room = hotel.check_in('Alice', 'District A')

      expect(room).to eq(1)
      expect(hotel.rooms[0]).to eq({ name: 'Alice', district: 'District A' })
    end

    it 'fills gaps after checkout' do
      hotel = described_class.new
      hotel.create_hotel(3)
      hotel.check_in('Alice', 'District A')
      hotel.check_in('Bob', 'District B')
      hotel.checkout(1)

      room = hotel.check_in('Charlie', 'District C')

      expect(room).to eq(1)
    end

    it 'raises HotelFullError when all rooms occupied' do
      hotel = described_class.new
      hotel.create_hotel(2)
      hotel.check_in('Alice', 'District A')
      hotel.check_in('Bob', 'District B')

      expect { hotel.check_in('Charlie', 'District C') }
        .to raise_error(HotelRegistration::HotelFullError)
    end
  end

  describe '#checkout' do
    it 'frees the room' do
      hotel = described_class.new
      hotel.create_hotel(3)
      hotel.check_in('Alice', 'District A')

      hotel.checkout(1)

      expect(hotel.rooms[0]).to be_nil
    end
  end
end
