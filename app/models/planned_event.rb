class PlannedEvent < ApplicationRecord
  PRIZE_TIERS = {
    "economic" => "Econômica",
    "medium" => "Média",
    "maximum" => "Máxima",
  }.freeze
  TEAM_RANGE = (4..6)

  has_many :planned_event_costs, -> { order(:id) }, dependent: :destroy, inverse_of: :planned_event

  validates :name, :date, presence: true
  validates :teams, numericality: { only_integer: true, in: TEAM_RANGE }
  validates :line_per_team, numericality: { only_integer: true, greater_than: 0 }
  validates :goalkeepers_per_team, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :prize_tier, inclusion: { in: PRIZE_TIERS.keys }
  validates :monthly_registration, :daily_registration, numericality: { greater_than_or_equal_to: 0 }

  scope :upcoming, -> { where(date: Time.zone.today..).order(:date) }

  def self.build_from(setting, attributes = {})
    new({
      line_per_team: setting.line_per_team,
      goalkeepers_per_team: setting.goalkeepers_per_team,
      monthly_registration: setting.monthly_registration,
      daily_registration: setting.daily_registration,
    }.merge(attributes.to_h.symbolize_keys))
  end

  def people
    teams.to_i * (line_per_team.to_i + goalkeepers_per_team.to_i)
  end

  def goalkeepers
    teams.to_i * goalkeepers_per_team.to_i
  end

  def total_cost
    planned_event_costs.sum(&:total)
  end

  def costs_by_kind
    planned_event_costs.group_by(&:kind_label).transform_values { |costs| costs.sum(&:total) }
  end

  def prize_tier_label
    PRIZE_TIERS.fetch(prize_tier, prize_tier)
  end

  def build_default_costs(setting)
    default_cost_lines(setting).each do |kind, quantity, unit_amount|
      next unless quantity.positive?

      planned_event_costs.build(kind: kind, quantity: quantity, unit_amount: unit_amount)
    end
  end

  def headcount_mismatch?
    quantity_of("barbecue") != people || quantity_of("goalkeepers") != goalkeepers
  end

  private

  def default_cost_lines(setting)
    [
      ["referee", setting.matches_per_event, setting.cost_per_match],
      ["barbecue", people, setting.bbq_per_person],
      ["goalkeepers", goalkeepers, setting.goalkeeper_extra],
      ["prize", 1, setting.prize_for(prize_tier)],
    ]
  end

  def quantity_of(kind)
    planned_event_costs.select { |cost| cost.kind == kind }.sum(&:quantity)
  end
end
