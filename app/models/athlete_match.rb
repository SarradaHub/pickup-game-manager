class AthleteMatch < ApplicationRecord
  self.table_name = "attendances"

  belongs_to :athlete, foreign_key: :person_id, inverse_of: :athlete_matches
  belongs_to :match, foreign_key: :session_id, inverse_of: :athlete_matches

  validates :person_id, uniqueness: { scope: :session_id }
  validates :role, inclusion: { in: ->(_attendance) { Catalog.keys(:attendance_roles) } }
end
