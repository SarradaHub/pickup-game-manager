class FinancialPlanning
  # Comparação dos times permitidos nas três faixas de prêmio, com as despesas padrão da configuração.
  class EventMatrix
    Cell = Data.define(:teams, :prize_tier, :people, :cost, :daily_by_cash)

    attr_reader :setting, :cash_levels

    def initialize(setting:, cash_levels:)
      @setting = setting
      @cash_levels = cash_levels
    end

    def rows
      setting.event_team_range.flat_map do |teams|
        PlannedEvent.prize_tier_keys.map { |tier| build_cell(teams, tier) }
      end
    end

    private

    def build_cell(teams, tier)
      event = PlannedEvent.build_from(setting, teams: teams, prize_tier: tier)
      event.build_default_costs(setting)
      daily = cash_levels.transform_values do |cash|
        FinancialPlanning::EventBreakEven.new(event: event, cash: cash).break_even_daily
      end
      Cell.new(teams: teams, prize_tier: tier, people: event.people, cost: event.total_cost, daily_by_cash: daily)
    end
  end
end
