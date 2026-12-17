module Patron
  class Pelada < ApplicationRecord
    self.table_name = "peladas"

    has_many :pelada_players, class_name: "Patron::PeladaPlayer", inverse_of: :pelada
    has_many :players, through: :pelada_players, class_name: "Patron::Player"
  end
end
