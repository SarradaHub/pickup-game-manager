require "rails_helper"

RSpec.describe(FinancialPlanning) do
  let(:setting) { FinancialSetting.new }

  describe ".monthly_revenue" do
    it "calcula a rotina realista da planilha" do
      revenue = described_class.monthly_revenue(setting, mensalistas: 18, diarias: 20)

      expect(revenue).to(eq(930))
      expect((revenue - setting.rent) * setting.months_per_quarter).to(eq(840))
    end

    it "soma quatro amistosos 6v6 por mês" do
      friendly = described_class.friendly_game_revenue(setting, players_per_team: 6) * 4

      expect(described_class.monthly_revenue(setting, mensalistas: 18, diarias: 20, friendly: friendly)).to(eq(1650))
    end
  end

  describe ".friendly_game_revenue" do
    it "cobra os dois times por padrão e um time quando pedido" do
      expect(described_class.friendly_game_revenue(setting, players_per_team: 8)).to(eq(240))
      expect(described_class.friendly_game_revenue(setting, players_per_team: 8, teams: 1)).to(eq(120))
    end
  end

  describe ".mensalistas_for" do
    it "arredonda 40% como a planilha" do
      expect(described_class.mensalistas_for(36)).to(eq(14))
      expect(described_class.mensalistas_for(45)).to(eq(18))
      expect(described_class.mensalistas_for(54)).to(eq(22))
    end

    it "usa a proporção informada" do
      expect(described_class.mensalistas_for(45, share: 0.5)).to(eq(23))
    end
  end

  describe ".ceil_div" do
    it "arredonda para cima e não divide por zero" do
      expect(described_class.ceil_div(650, 35)).to(eq(19))
      expect(described_class.ceil_div(650, 0)).to(be_nil)
    end
  end
end
