class FinancialSetting < ApplicationRecord
  CATEGORY_NAMES = {
    monthly_category: %w(Mensal monthly),
    daily_category: %w(Diário daily),
    friendly_category: %w(Amistoso friendly),
  }.freeze
  MONEY_FIELDS = %i(
    rent monthly_fee daily_fee friendly_fee monthly_registration daily_registration
    prize_economic prize_medium prize_maximum cost_per_match bbq_per_person goalkeeper_extra
  ).freeze
  COUNT_FIELDS = %i(
    weekend_floor weekends_per_month months_per_quarter matches_per_event line_per_team goalkeepers_per_team
  ).freeze

  belongs_to :monthly_category, class_name: "TransactionCategory", optional: true
  belongs_to :daily_category, class_name: "TransactionCategory", optional: true
  belongs_to :friendly_category, class_name: "TransactionCategory", optional: true

  validates(*MONEY_FIELDS, numericality: { greater_than_or_equal_to: 0 })
  validates(*COUNT_FIELDS, numericality: { only_integer: true, greater_than_or_equal_to: 0 })
  validates :monthly_fee, :daily_fee, :weekends_per_month, :line_per_team, numericality: { greater_than: 0 }

  def self.current
    setting = first || new
    setting.daily_charges_started_at ||= Time.current
    setting.assign_missing_categories
    setting.save! if setting.new_record? || setting.changed?
    setting
  end

  def assign_missing_categories
    CATEGORY_NAMES.each do |association, names|
      next if public_send(association)

      public_send(:"#{association}=", names.lazy.filter_map { |name| TransactionCategory.find_by(name: name) }.first)
    end
  end

  def prize_for(tier)
    public_send(:"prize_#{tier}")
  end
end
