class PersonProfile < ApplicationRecord
  belongs_to :athlete, foreign_key: :person_id, inverse_of: :person_profile
end
