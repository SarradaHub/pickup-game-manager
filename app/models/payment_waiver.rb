class PaymentWaiver < ApplicationRecord
  belongs_to :athlete, foreign_key: :person_id, inverse_of: :payment_waivers

  validates :billing_on, presence: true, uniqueness: { scope: :person_id }
end
