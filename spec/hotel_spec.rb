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

  describe '#status' do
    it 'returns only occupied rooms' do
      hotel = described_class.new
      hotel.create_hotel(3)
      hotel.check_in('Alice', 'District A')
      hotel.check_in('Bob', 'District B')

      status = hotel.status

      expect(status).to eq({
                             rooms: [
                               { room_number: 1, guest_name: 'Alice', district: 'District A' },
                               { room_number: 2, guest_name: 'Bob', district: 'District B' }
                             ]
                           })
    end
  end

  describe '#guests_by_district' do
    it 'returns guests from specified district' do
      hotel = described_class.new
      hotel.create_hotel(5)
      hotel.check_in('Alice', 'District A')
      hotel.check_in('Bob', 'District A')
      hotel.check_in('Charlie', 'District B')

      guests = hotel.guests_by_district('District A')

      expect(guests).to eq(%w[Alice Bob])
    end
  end

  describe '#rooms_by_district' do
    it 'returns room numbers for specified district' do
      hotel = described_class.new
      hotel.create_hotel(5)
      hotel.check_in('Alice', 'District A')
      hotel.check_in('Bob', 'District B')
      hotel.check_in('Charlie', 'District A')

      rooms = hotel.rooms_by_district('District A')

      expect(rooms).to eq([1, 3])
    end
  end

  describe '#find_guest_room' do
    it 'returns room number for checked-in guest' do
      hotel = described_class.new
      hotel.create_hotel(3)
      hotel.check_in('Alice', 'District A')

      expect(hotel.find_guest_room('Alice')).to eq(1)
    end

    it 'returns nil for non-existent guest' do
      hotel = described_class.new
      hotel.create_hotel(3)

      expect(hotel.find_guest_room('NonExistent')).to be_nil
    end
  end
end
