class FinancialSetting < ApplicationRecord
  MONEY_FIELDS = %i(
    rent monthly_fee daily_fee friendly_fee monthly_registration daily_registration
    prize_economic prize_medium prize_maximum cost_per_match bbq_per_person goalkeeper_extra
  ).freeze
  COUNT_FIELDS = %i(
    weekend_floor weekends_per_month months_per_quarter matches_per_event line_per_team goalkeepers_per_team
    mensalista_percent event_teams_min event_teams_max projection_months cash_flow_months cash_flow_years
    capacity_min capacity_max friendly_teams friendly_players_per_team max_discount_percent
  ).freeze

  attribute :match_formats, :string, default: -> { Catalog.default_match_formats }

  belongs_to :monthly_category, class_name: "TransactionCategory", optional: true
  belongs_to :daily_category, class_name: "TransactionCategory", optional: true
  belongs_to :friendly_category, class_name: "TransactionCategory", optional: true

  validates(*MONEY_FIELDS, numericality: { greater_than_or_equal_to: 0 })
  validates(*COUNT_FIELDS, numericality: { only_integer: true, greater_than_or_equal_to: 0 })
  validates :monthly_fee, :daily_fee, :weekends_per_month, :line_per_team, numericality: { greater_than: 0 }
  validates :mensalista_percent, :max_discount_percent, numericality: {
    only_integer: true,
    greater_than_or_equal_to: ->(_setting) { Catalog.bound(:percent).begin },
    less_than_or_equal_to: ->(_setting) { Catalog.bound(:percent).end },
  }
  validates :event_teams_min, :event_teams_max, numericality: {
    only_integer: true,
    greater_than_or_equal_to: ->(_setting) { Catalog.bound(:event_teams).begin },
    less_than_or_equal_to: ->(_setting) { Catalog.bound(:event_teams).end },
  }
  validates :projection_months, :cash_flow_months, numericality: {
    only_integer: true,
    greater_than_or_equal_to: ->(_setting) { Catalog.bound(:months).begin },
    less_than_or_equal_to: ->(_setting) { Catalog.bound(:months).end },
  }
  validates :cash_flow_years, numericality: {
    only_integer: true,
    greater_than_or_equal_to: ->(_setting) { Catalog.bound(:years).begin },
    less_than_or_equal_to: ->(_setting) { Catalog.bound(:years).end },
  }
  validates :capacity_min, :capacity_max, numericality: {
    only_integer: true,
    greater_than_or_equal_to: ->(_setting) { Catalog.bound(:capacity).begin },
    less_than_or_equal_to: ->(_setting) { Catalog.bound(:capacity).end },
  }
  validates :friendly_teams, :friendly_players_per_team, numericality: { only_integer: true, greater_than: 0 }
  validates :match_formats, presence: true
  validate :ranges_are_ordered
  validate :weekend_floor_fits_capacity
  validate :match_formats_are_listed

  def self.current
    setting = first || new
    setting.daily_charges_started_at ||= Time.current
    setting.assign_missing_categories
    setting.save! if setting.new_record? || setting.changed?
    setting
  end

  def assign_missing_categories
    Catalog.category_names.each do |association, names|
      next if public_send(association)

      category = names.lazy.filter_map { |name| TransactionCategory.find_by(name: name) }.first
      category ||= TransactionCategory.find_or_create_by!(name: names.first)
      public_send(:"#{association}=", category)
    end
  end

  def prize_for(tier)
    public_send(Catalog.prize_setting_field(tier))
  end

  def mensalista_share
    mensalista_percent.to_d / 100
  end

  def diarista_percent
    100 - mensalista_percent.to_i
  end

  def event_team_range
    event_teams_min..event_teams_max
  end

  def capacity_range
    capacity_min..capacity_max
  end

  def match_format_list
    match_formats.to_s.lines.map(&:strip).compact_blank.uniq
  end

  def default_event_teams
    preferred = Catalog.limit(:default_event_teams)
    event_team_range.cover?(preferred) ? preferred : event_teams_min
  end

  private

  def ranges_are_ordered
    errors.add(:event_teams_max, "deve ser maior ou igual ao mínimo") if event_teams_max.to_i < event_teams_min.to_i
    errors.add(:capacity_max, "deve ser maior ou igual ao mínimo") if capacity_max.to_i < capacity_min.to_i
  end

  def weekend_floor_fits_capacity
    return if weekend_floor.blank? || capacity_range.cover?(weekend_floor)

    errors.add(:weekend_floor, "precisa ficar entre o mínimo e o máximo de vagas")
  end

  def match_formats_are_listed
    errors.add(:match_formats, "precisa ter pelo menos um formato") if match_format_list.empty?
  end
end
