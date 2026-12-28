# Fórmulas da planilha "Planejamento Financeiro — Pelada e Campeonato Trimestral".
# Não usa EquilibriumPoint: a conta do evento é outra.
class FinancialPlanning
  def self.default_mensalista_share
    Catalog.limit(:fallback_mensalista_percent).to_d / 100
  end

  def self.monthly_revenue(setting, mensalistas:, diarias:, friendly: 0)
    (mensalistas * setting.monthly_fee) + (diarias * setting.daily_fee) + friendly.to_d
  end

  def self.friendly_game_revenue(setting, players_per_team: nil, teams: nil)
    players = players_per_team || setting.friendly_players_per_team
    team_count = teams || setting.friendly_teams
    team_count * players * setting.friendly_fee
  end

  def self.mensalistas_for(people, share: default_mensalista_share)
    (people * share.to_d).round(half: :up).to_i
  end

  def self.ceil_div(amount, divisor)
    return nil unless divisor.to_d.positive?

    (amount.to_d / divisor.to_d).ceil
  end

  def self.status_for(balance)
    balance.negative? ? "Déficit" : "Superávit"
  end
end
