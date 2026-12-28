class FinancialPlanning
  # Pior mês, média e melhor mês dos pagamentos recentes viram as três projeções.
  class AttendanceProjection
    def self.scenarios
      Catalog.labels(:projection_scenarios).transform_keys(&:to_sym)
    end

    Scenario = Data.define(:key, :label, :mensalistas, :diarias, :friendly, :revenue, :surplus)
    MonthRow = Data.define(:month, :mensalistas, :diarias, :friendly)

    attr_reader :setting, :today

    def initialize(setting:, today: Time.zone.today)
      @setting = setting
      @today = today
    end

    def months
      @months ||= window.map do |month|
        MonthRow.new(
          month: month,
          mensalistas: mensalista_counts.fetch(month, 0),
          diarias: diaria_counts.fetch(month, 0),
          friendly: friendly_sums.fetch(month, 0).to_d,
        )
      end
    end

    def empty?
      months.all? { |row| row.mensalistas.zero? && row.diarias.zero? }
    end

    def scenarios
      @scenarios ||= self.class.scenarios.to_h { |key, label| [key, build_scenario(key, label)] }
    end

    def cash_at(date, scenario_key, current_cash)
      current_cash + (scenarios.fetch(scenario_key).surplus * self.class.full_months_between(today, date))
    end

    def self.full_months_between(from, to)
      months = ((to.year * 12) + to.month) - ((from.year * 12) + from.month)
      months -= 1 if to.day < from.day
      [months, 0].max
    end

    private

    def build_scenario(key, label)
      mensalistas = pick(key, months.map(&:mensalistas)).ceil
      diarias = pick(key, months.map(&:diarias)).ceil
      friendly = pick(key, months.map(&:friendly)).round(2)
      revenue = FinancialPlanning.monthly_revenue(setting, mensalistas: mensalistas, diarias: diarias,
                                                           friendly: friendly)
      Scenario.new(key: key, label: label, mensalistas: mensalistas, diarias: diarias, friendly: friendly,
                   revenue: revenue, surplus: revenue - setting.rent)
    end

    def pick(key, values)
      return 0.to_d if empty?

      case Catalog.scenario_pick(key)
      when "min" then values.min.to_d
      when "max" then values.max.to_d
      else values.sum.to_d / values.size
      end
    end

    def closed_months
      setting.projection_months.presence || Catalog.limit(:fallback_projection_months)
    end

    def window
      first = today.beginning_of_month << closed_months
      closed = (0...closed_months).map { |offset| first >> offset }
      current = today.beginning_of_month
      active_current_month? ? closed + [current] : closed
    end

    def active_current_month?
      category_ids = [setting.monthly_category_id, setting.daily_category_id].compact
      Payment.paid.exists?(transaction_category_id: category_ids, date: today.all_month)
    end

    def mensalista_counts
      @mensalista_counts ||= by_month(paid_in(setting.monthly_category_id, range)).distinct.count(:person_id)
    end

    def diaria_counts
      @diaria_counts ||= by_month(paid_in(setting.daily_category_id, range)).count
    end

    def friendly_sums
      return {} unless setting.friendly_category_id

      @friendly_sums ||= by_month(Income.where(transaction_category_id: setting.friendly_category_id, date: range))
                         .sum(:unit_value)
    end

    def paid_in(category_id, dates)
      return Payment.none unless category_id

      Payment.paid.where(transaction_category_id: category_id, date: dates)
    end

    def by_month(scope)
      scope.group(Arel.sql("date_trunc('month', date)::date"))
    end

    def range
      (today.beginning_of_month << closed_months)..today.end_of_month
    end
  end
end
