module Patron
  class ApplicationRecord < ActiveRecord::Base
    self.abstract_class = true

    def self.connected?
      ENV["PATRON_DATABASE_URL"].present?
    end

    def self.connect
      establish_connection(:patron)
    end

    def self.disconnect
      connection_pool.disconnect!
    rescue StandardError
      nil
    end
  end
end
