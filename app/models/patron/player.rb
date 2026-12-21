module Patron
  class Player < ApplicationRecord
    self.table_name = "people"

    has_many :pelada_players, class_name: "Patron::PeladaPlayer", foreign_key: :person_id, inverse_of: :player
  end
end
