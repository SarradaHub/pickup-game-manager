module Patron
  class PeladaPlayer < ApplicationRecord
    self.table_name = "pelada_players"

    belongs_to :pelada, class_name: "Patron::Pelada", inverse_of: :pelada_players
    belongs_to :player, class_name: "Patron::Player", inverse_of: :pelada_players
  end
end
