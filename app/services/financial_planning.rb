# Calculadora da planilha de pelada e campeonato trimestral.
# Não usa EquilibriumPoint: a fórmula da planilha é outra.
class FinancialPlanning
  DEFAULTS = {
    monthly_fee: 35,
    daily_fee: 15,
    friendly_fee: 15,
    rent: 650,
    months_per_quarter: 3,
    mensalistas: 18,
    diarias: 20,
    amistosos: 0,
    players_per_side: 6,
    teams: 5,
    line_per_team: 8,
    gk_per_team: 1,
    prize: 240,
    matches_per_event: 10,
    cost_per_match: 80,
    bbq_per_person: 80,
    gk_extra: 80,
    monthly_registration: 50,
    cash_levels: [150, 675, 840, 1200, 3000],
    events_per_year: 4,
    annual_monthly_revenue: 660,
    annual_rent: 650,
    annual_event_cost: 4400,
    annual_mensalistas: 10,
    annual_diaristas: 26,
    annual_monthly_registration: 50,
    annual_daily_registration: 100,
    single_fund: 3000,
  }.freeze

  def self.from_params(params)
    source = params || {}
    DEFAULTS.each_with_object({}) do |(key, default), acc|
      acc[key] = key == :cash_levels ? cash_levels(source, default) : integer(source, key, default)
    end
  end

  def self.monthly(inputs)
    values = DEFAULTS.merge(inputs)
    revenue = (values[:mensalistas] * values[:monthly_fee]) +
              (values[:diarias] * values[:daily_fee]) +
              (values[:amistosos] * 2 * values[:players_per_side] * values[:friendly_fee])
    surplus = revenue - values[:rent]
    {
      revenue: revenue,
      rent: values[:rent],
      surplus: surplus,
      quarterly_cash: surplus * values[:months_per_quarter],
    }
  end

  def self.event(inputs)
    values = DEFAULTS.merge(inputs)
    people = event_people(values)
    match_cost = values[:matches_per_event] * values[:cost_per_match]
    barbecue = event_barbecue(people, values)
    cost = values[:prize] + match_cost + barbecue
    mensalistas = (people * 0.4).round
    diaristas = people - mensalistas
    mensalista_revenue = mensalistas * values[:monthly_registration]
    {
      line_players: values[:teams] * values[:line_per_team],
      goalkeepers: values[:teams] * values[:gk_per_team],
      people: people,
      match_cost: match_cost,
      barbecue: barbecue,
      cost: cost,
      mensalistas: mensalistas,
      diaristas: diaristas,
      mensalista_revenue: mensalista_revenue,
      daily_fees: daily_fees(cost - mensalista_revenue, diaristas, values[:cash_levels]),
    }
  end

  def self.single_fee(cost:, fund:, people:)
    return 0 if people <= 0

    ((cost - fund).to_f / people).ceil
  end

  def self.annual(inputs)
    values = DEFAULTS.merge(inputs)
    annual_revenue = values[:annual_monthly_revenue] * 12
    annual_rent = values[:annual_rent] * 12
    annual_cash = annual_revenue - annual_rent
    cash_per_event = Rational(annual_cash, values[:events_per_year])
    inscription_revenue = (values[:annual_mensalistas] * values[:annual_monthly_registration]) +
                          (values[:annual_diaristas] * values[:annual_daily_registration])
    event_balance = inscription_revenue + cash_per_event - values[:annual_event_cost]
    annual_balance = event_balance * values[:events_per_year]
    {
      annual_revenue: annual_revenue,
      annual_rent: annual_rent,
      annual_cash: annual_cash,
      cash_per_event: cash_per_event.to_f,
      inscription_revenue: inscription_revenue,
      event_balance: event_balance.to_f,
      annual_balance: annual_balance.to_f,
      status: annual_balance.negative? ? "Déficit" : "Superávit",
    }
  end

  def self.event_people(values)
    (values[:teams] * values[:line_per_team]) + (values[:teams] * values[:gk_per_team])
  end
  private_class_method :event_people

  def self.event_barbecue(people, values)
    (people * values[:bbq_per_person]) + ((values[:teams] * values[:gk_per_team]) * values[:gk_extra])
  end
  private_class_method :event_barbecue

  def self.daily_fees(balance_for_daily, diaristas, cash_levels)
    fees = Array(cash_levels).map do |cash|
      next nil if diaristas.zero?

      (balance_for_daily - cash).to_f / diaristas
    end
    Array(cash_levels).zip(fees)
  end
  private_class_method :daily_fees

  def self.integer(params, key, default)
    raw = params[key]
    raw = params[key.to_s] if raw.nil?
    return default if raw.nil? || raw == ""

    Integer(raw)
  rescue ArgumentError, TypeError
    default
  end
  private_class_method :integer

  def self.cash_levels(params, default)
    raw = params[:cash_levels]
    raw = params["cash_levels"] if raw.nil?
    return default if raw.nil? || raw == ""
    return raw.map { |value| Integer(value) } if raw.is_a?(Array)

    raw.to_s.split(",").map { |value| Integer(value.strip) }
  rescue ArgumentError, TypeError
    default
  end
  private_class_method :cash_levels
end
