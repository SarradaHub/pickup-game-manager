class Match < ApplicationRecord
  self.table_name = "sessions"
  self.implicit_order_column = "created_at"

  alias_attribute :date, :played_on

  has_many :payments, foreign_key: :session_id, inverse_of: :match, dependent: nil
  has_many :athlete_matches, foreign_key: :session_id, inverse_of: :match, dependent: :destroy
  has_many :athletes, through: :athlete_matches

  validates :date, presence: true
  validates :location, presence: true
  validates :played_on, uniqueness: { scope: :location }

  before_destroy :release_payments
  after_commit :move_daily_charges, on: :update, if: :saved_change_to_played_on?
  after_commit :sync_daily_charges, on: %i(create update)

  private

  def release_payments
    sibling = Match.where(played_on: played_on).where.not(id: id).order(:created_at).first
    payments.update_all(session_id: sibling&.id) # rubocop:disable Rails/SkipsModelValidations
  end

  def move_daily_charges
    Payments::SyncPendingDailyPayments.move_session(self)
  end

  def sync_daily_charges
    Payments::SyncPendingDailyPayments.call
  end
end
