module Patron
  class ApplicationRecord < ActiveRecord::Base
    self.abstract_class = true

    def self.connected?
      ENV["PATRON_DATABASE_URL"].present?
    end

    connects_to database: { writing: :patron, reading: :patron } if connected?
  end
end
