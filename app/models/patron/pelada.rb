module Patron
  class Pelada < ApplicationRecord
    self.table_name = "sessions"

    has_many :pelada_players, class_name: "Patron::PeladaPlayer", foreign_key: :session_id, inverse_of: :pelada
    has_many :players, through: :pelada_players, class_name: "Patron::Player"

    scope :played, -> { where(played_on: ..Date.current) }
  end
end
