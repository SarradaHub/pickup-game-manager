module Patron
  class PeladaPlayer < ApplicationRecord
    self.table_name = "attendances"

    belongs_to :pelada, class_name: "Patron::Pelada", foreign_key: :session_id, inverse_of: :pelada_players
    belongs_to :player, class_name: "Patron::Player", foreign_key: :person_id, inverse_of: :pelada_players
  end
end
