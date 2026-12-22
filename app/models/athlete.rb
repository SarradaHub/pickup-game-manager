class Athlete < ApplicationRecord
  self.table_name = "people"
  self.implicit_order_column = "created_at"

  has_one :person_profile, foreign_key: :person_id, inverse_of: :athlete, dependent: :destroy, autosave: true
  has_one :goalkeeper, foreign_key: :person_id, inverse_of: :athlete, dependent: :destroy
  has_many :payments, foreign_key: :person_id, inverse_of: :athlete, dependent: :destroy
  has_many :payment_waivers, foreign_key: :person_id, inverse_of: :athlete, dependent: :delete_all
  has_many :athlete_matches, foreign_key: :person_id, inverse_of: :athlete, dependent: :destroy
  has_many :matches, through: :athlete_matches

  attribute :joined_at, default: -> { Time.current }

  validates :name, presence: true

  after_create_commit -> { Payments::SyncPendingDailyPayments.call }

  delegate :phone, :date_of_birth, to: :person_profile, allow_nil: true

  def phone=(value)
    assign_profile(phone: value.to_s.strip.presence)
  end

  def date_of_birth=(value)
    assign_profile(date_of_birth: value.presence)
  end

  private

  def assign_profile(attributes)
    return if person_profile.nil? && attributes.values.all?(&:nil?)

    (person_profile || build_person_profile).assign_attributes(attributes)
  end
end
