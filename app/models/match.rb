class Match < ApplicationRecord
  self.table_name = "sessions"
  self.implicit_order_column = "created_at"

  alias_attribute :date, :played_on

  def self.status_options
    Catalog.options(:match_statuses)
  end

  has_many :payments, foreign_key: :session_id, inverse_of: :match, dependent: nil
  has_many :athlete_matches, foreign_key: :session_id, inverse_of: :match, dependent: :destroy
  has_many :athletes, through: :athlete_matches

  validates :date, presence: true
  validates :location, presence: true
  validates :played_on, uniqueness: { scope: :location }
  validates :status, inclusion: { in: ->(_match) { Catalog.keys(:match_statuses) } }
  validates :capacity, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validate :format_is_configured
  validate :capacity_within_setting_range
  validates :court_cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  before_validation :apply_game_defaults

  scope :scheduled, -> { where(status: "scheduled") }

  before_destroy :release_payments
  after_commit :move_daily_charges, on: :update, if: :saved_change_to_played_on?
  after_commit :sync_daily_charges, on: %i(create update)

  def display_title
    title.presence || location
  end

  def status_label
    Catalog.label(:match_statuses, status)
  end

  def confirmed_count
    athlete_matches.size
  end

  def expected_balance(daily_fee)
    (confirmed_count * daily_fee.to_d) - court_cost.to_d
  end

  private

  def format_is_configured
    return if format.blank?

    allowed = FinancialSetting.current.match_format_list
    allowed << format_in_database if persisted?
    errors.add(:format, :inclusion) unless allowed.include?(format)
  end

  def capacity_within_setting_range
    return if capacity.blank?

    range = FinancialSetting.current.capacity_range
    return if range.cover?(capacity)
    return if persisted? && capacity == capacity_in_database

    errors.add(:capacity, "precisa ficar entre #{range.min} e #{range.max}")
  end

  def apply_game_defaults
    self.title = location if title.blank? && location.present?
    self.status = Catalog.default_match_status if status.blank?
    setting = FinancialSetting.current
    self.capacity ||= setting.weekend_floor
    return if court_cost.present? || setting.weekends_per_month.to_i <= 0

    self.court_cost = setting.rent / setting.weekends_per_month
  end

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
