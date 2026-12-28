class FinancialPlanning
  # Equilíbrio de um evento para um valor de caixa, com a divisão de mensalistas gravada no evento.
  class EventBreakEven
    attr_reader :event, :cash

    def initialize(event:, cash:)
      @event = event
      @cash = cash.to_d
    end

    def cost
      @cost ||= event.total_cost
    end

    delegate :people, to: :event

    def mensalistas
      FinancialPlanning.mensalistas_for(people, share: event.mensalista_share)
    end

    def diaristas
      people - mensalistas
    end

    def shortfall
      [cost - cash, 0].max
    end

    def break_even_daily
      daily_fee_for(event.monthly_registration)
    end

    def break_even_monthly
      FinancialPlanning.ceil_div([cost - (diaristas * event.daily_registration) - cash, 0].max, mensalistas)
    end

    def daily_fee_for(monthly_fee)
      FinancialPlanning.ceil_div([cost - (mensalistas * monthly_fee.to_d) - cash, 0].max, diaristas)
    end

    def daily_discount
      discount(event.daily_registration, break_even_daily)
    end

    def monthly_discount
      discount(event.monthly_registration, break_even_monthly)
    end

    def reference_collected
      (mensalistas * event.monthly_registration) + (diaristas * event.daily_registration) + cash
    end

    def balance
      reference_collected - cost
    end

    def people_needed
      FinancialPlanning.ceil_div(shortfall, average_registration)
    end

    def people_needed_split
      return nil unless people_needed

      needed_mensalistas = FinancialPlanning.mensalistas_for(people_needed, share: event.mensalista_share)
      { mensalistas: needed_mensalistas, diaristas: people_needed - needed_mensalistas }
    end

    def within_capacity?
      people_needed.present? && people_needed <= people
    end

    def single_fee
      FinancialPlanning.ceil_div(shortfall, people)
    end

    def status
      return "Superávit" if shortfall.zero?
      return discount_or_equilibrium unless balance.negative?

      cash.positive? ? "Déficit" : "Falta de caixa"
    end

    def simulation(monthly_fee)
      daily_fee = daily_fee_for(monthly_fee)
      {
        monthly_fee: monthly_fee.to_d,
        daily_fee: daily_fee,
        daily_discount: discount(event.daily_registration, daily_fee),
        monthly_discount: discount(event.monthly_registration, monthly_fee.to_d),
      }
    end

    private

    def average_registration
      share = event.mensalista_share
      (share * event.monthly_registration) + ((1 - share) * event.daily_registration)
    end

    def discount(reference, fee)
      return nil if fee.nil?

      value = reference - fee
      value.positive? ? value : 0
    end

    def discount_or_equilibrium
      daily_discount.to_d.positive? ? "Desconto viabilizado" : "Superávit"
    end
  end
end
