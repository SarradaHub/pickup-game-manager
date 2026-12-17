module Patron
  class Player < ApplicationRecord
    self.table_name = "players"

    has_many :pelada_players, class_name: "Patron::PeladaPlayer", foreign_key: :player_id, inverse_of: :player
  end
end
