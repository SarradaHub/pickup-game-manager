# Fórmulas da planilha "Planejamento Financeiro — Pelada e Campeonato Trimestral".
# Não usa EquilibriumPoint: a conta do evento é outra.
class FinancialPlanning
  MENSALISTA_SHARE = Rational(2, 5)

  def self.monthly_revenue(setting, mensalistas:, diarias:, friendly: 0)
    (mensalistas * setting.monthly_fee) + (diarias * setting.daily_fee) + friendly.to_d
  end

  def self.friendly_game_revenue(setting, players_per_team:, teams: 2)
    teams * players_per_team * setting.friendly_fee
  end

  def self.mensalistas_for(people)
    (people * MENSALISTA_SHARE).round(half: :up)
  end

  def self.ceil_div(amount, divisor)
    return nil unless divisor.to_d.positive?

    (amount.to_d / divisor.to_d).ceil
  end

  def self.status_for(balance)
    balance.negative? ? "Déficit" : "Superávit"
  end
end
