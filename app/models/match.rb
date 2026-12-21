class Match < ApplicationRecord
  self.table_name = "sessions"
  self.implicit_order_column = "created_at"

  alias_attribute :date, :played_on

  has_many :payments, foreign_key: :session_id, inverse_of: :match, dependent: :destroy
  has_many :athlete_matches, foreign_key: :session_id, inverse_of: :match, dependent: :destroy
  has_many :athletes, through: :athlete_matches

  validates :date, presence: true
  validates :location, presence: true
  validates :played_on, uniqueness: { scope: :location }
end
