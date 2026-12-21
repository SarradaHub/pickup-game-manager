class Goalkeeper < ApplicationRecord
  belongs_to :athlete, foreign_key: :person_id, inverse_of: :goalkeeper
end
