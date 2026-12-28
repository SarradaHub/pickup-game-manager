class PlannedEvent < ApplicationRecord
  def self.prize_tier_options
    Catalog.options(:prize_tiers)
  end

  def self.prize_tier_keys
    Catalog.keys(:prize_tiers)
  end

  has_many :planned_event_costs, -> { order(:id) }, dependent: :destroy, inverse_of: :planned_event

  validates :name, :date, presence: true
  validates :teams, numericality: { only_integer: true, greater_than: 0 }
  validates :mensalista_percent, numericality: { only_integer: true, in: 0..100 }
  validate :teams_within_setting_range
  validates :line_per_team, numericality: { only_integer: true, greater_than: 0 }
  validates :goalkeepers_per_team, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :prize_tier, inclusion: { in: ->(_event) { PlannedEvent.prize_tier_keys } }
  validates :monthly_registration, :daily_registration, numericality: { greater_than_or_equal_to: 0 }

  scope :upcoming, -> { where(date: Time.zone.today..).order(:date) }

  def self.build_from(setting, attributes = {})
    new({
      line_per_team: setting.line_per_team,
      goalkeepers_per_team: setting.goalkeepers_per_team,
      monthly_registration: setting.monthly_registration,
      daily_registration: setting.daily_registration,
      mensalista_percent: setting.mensalista_percent,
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
    Catalog.label(:prize_tiers, prize_tier)
  end

  def mensalista_share
    mensalista_percent.to_d / 100
  end

  def diarista_percent
    100 - mensalista_percent.to_i
  end

  def build_default_costs(setting)
    default_cost_lines(setting).each do |kind, quantity, unit_amount|
      next unless quantity.positive?

      planned_event_costs.build(kind: kind, quantity: quantity, unit_amount: unit_amount)
    end
  end

  def headcount_mismatch?
    Catalog.default_event_costs.any? do |line|
      expected = expected_cost_quantity(line.fetch(:quantity))
      !expected.nil? && quantity_of(line.fetch(:kind)) != expected
    end
  end

  private

  def default_cost_lines(setting)
    Catalog.default_event_costs.map do |line|
      [line.fetch(:kind), cost_quantity(line.fetch(:quantity), setting), cost_amount(line.fetch(:amount), setting)]
    end
  end

  def cost_quantity(source, setting)
    return source if source.is_a?(Integer)

    expected_cost_quantity(source) || setting.public_send(source)
  end

  def expected_cost_quantity(source)
    case source.to_s
    when "people" then people
    when "goalkeepers" then goalkeepers
    end
  end

  def cost_amount(source, setting)
    source.to_s == "prize_tier" ? setting.prize_for(prize_tier) : setting.public_send(source)
  end

  def quantity_of(kind)
    planned_event_costs.select { |cost| cost.kind == kind }.sum(&:quantity)
  end

  def teams_within_setting_range
    return if teams.blank?

    range = FinancialSetting.current.event_team_range
    return if range.cover?(teams)
    return if persisted? && teams == teams_in_database

    errors.add(:teams, "precisa ficar entre #{range.min} e #{range.max}")
  end
end
