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
    values = DEFAULTS.each_with_object({}) do |(key, default), acc|
      acc[key] = key == :cash_levels ? cash_levels(source, default) : integer(source, key, default)
    end
    values
  end

  def self.monthly(mensalistas:, diarias:, amistosos:, players_per_side:, monthly_fee:, daily_fee:, friendly_fee:, rent:, months_per_quarter:)
    revenue = (mensalistas * monthly_fee) + (diarias * daily_fee) + (amistosos * 2 * players_per_side * friendly_fee)
    surplus = revenue - rent
    {
      revenue: revenue,
      rent: rent,
      surplus: surplus,
      quarterly_cash: surplus * months_per_quarter,
    }
  end

  def self.event(teams:, line_per_team:, gk_per_team:, prize:, matches_per_event:, cost_per_match:, bbq_per_person:, gk_extra:, monthly_registration:, cash_levels:)
    line_players = teams * line_per_team
    goalkeepers = teams * gk_per_team
    people = line_players + goalkeepers
    match_cost = matches_per_event * cost_per_match
    barbecue = (people * bbq_per_person) + (goalkeepers * gk_extra)
    cost = prize + match_cost + barbecue
    mensalistas = (people * 0.4).round
    diaristas = people - mensalistas
    mensalista_revenue = mensalistas * monthly_registration
    balance_for_daily = cost - mensalista_revenue
    fees = Array(cash_levels).map do |cash|
      next nil if diaristas.zero?

      (balance_for_daily - cash).to_f / diaristas
    end
    {
      line_players: line_players,
      goalkeepers: goalkeepers,
      people: people,
      match_cost: match_cost,
      barbecue: barbecue,
      cost: cost,
      mensalistas: mensalistas,
      diaristas: diaristas,
      mensalista_revenue: mensalista_revenue,
      daily_fees: Array(cash_levels).zip(fees),
    }
  end

  def self.single_fee(cost:, fund:, people:)
    return 0 if people <= 0

    ((cost - fund).to_f / people).ceil
  end

  def self.annual(monthly_revenue:, monthly_rent:, events_per_year:, event_cost:, mensalistas:, diaristas:, monthly_registration:, daily_registration:)
    annual_revenue = monthly_revenue * 12
    annual_rent = monthly_rent * 12
    annual_cash = annual_revenue - annual_rent
    cash_per_event = Rational(annual_cash, events_per_year)
    inscription_revenue = (mensalistas * monthly_registration) + (diaristas * daily_registration)
    event_balance = inscription_revenue + cash_per_event - event_cost
    annual_balance = event_balance * events_per_year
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
