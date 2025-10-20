# frozen_string_literal: true

module HotelRegistration
  class HotelFullError < StandardError; end

  class Hotel
    attr_reader :rooms

    def initialize
      @rooms = []
    end

    def create_hotel(room_count)
      @rooms = Array.new(room_count)
    end

    def check_in(name, district)
      clean_name = name.to_s.strip
      clean_district = district.to_s.strip

      index = @rooms.index(&:nil?)
      raise HotelFullError unless index

      @rooms[index] = { name: clean_name, district: clean_district }
      index + 1
    end

    def checkout(room_number)
      index = room_number.to_i - 1
      return if index.negative? || index >= @rooms.length

      @rooms[index] = nil
    end

    def status
      occupied_rooms = @rooms.each_with_index.filter_map do |guest, index|
        if guest
          { room_number: index + 1, guest_name: guest[:name], district: guest[:district] }
        end
      end
      { rooms: occupied_rooms }
    end

    def guests_by_district(district)
      @rooms.compact.select { |guest| guest[:district] == district }.map { |guest| guest[:name] }
    end

    def rooms_by_district(district)
      @rooms.each_with_index.select do |guest, _index|
        guest && guest[:district] == district
      end.map { |_guest, index| index + 1 }
    end

    def find_guest_room(name)
      clean_name = name.to_s.strip
      index = @rooms.index { |guest| guest && guest[:name] == clean_name }
      index ? index + 1 : nil
    end
  end
end
