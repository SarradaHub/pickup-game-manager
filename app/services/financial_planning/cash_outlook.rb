class FinancialPlanning
  # Caixa de hoje e caixa projetado numa data, por cenário.
  class CashOutlook
    CURRENT_LABEL = "Caixa atual".freeze

    attr_reader :projection, :breakdown

    def initialize(setting:, today: Time.zone.today)
      @projection = AttendanceProjection.new(setting: setting, today: today)
      @breakdown = CurrentCash.call
    end

    def current
      breakdown[:total]
    end

    def columns(date)
      projected = projection.scenarios.transform_values { |scenario| projection.cash_at(date, scenario.key, current) }
      { CURRENT_LABEL => current }.merge(projected.transform_keys(AttendanceProjection::SCENARIOS))
    end

    def realistic(date)
      projection.cash_at(date, :realistic, current)
    end
  end
end
