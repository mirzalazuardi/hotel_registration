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

  end
end
