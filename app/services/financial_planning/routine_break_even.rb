class FinancialPlanning
  # Quantos pagantes o aluguel do mês exige e se a projeção atinge o piso do fim de semana.
  class RoutineBreakEven
    attr_reader :setting

    def initialize(setting)
      @setting = setting
    end

    def mensalistas_only
      FinancialPlanning.ceil_div(setting.rent, setting.monthly_fee)
    end

    def diarias_only
      FinancialPlanning.ceil_div(setting.rent, setting.daily_fee)
    end

    def each_kind
      FinancialPlanning.ceil_div(setting.rent, setting.monthly_fee + setting.daily_fee)
    end

    def weekend_players(scenario)
      scenario.mensalistas + FinancialPlanning.ceil_div(scenario.diarias, setting.weekends_per_month).to_i
    end

    def below_floor?(scenario)
      weekend_players(scenario) < setting.weekend_floor
    end
  end
end
