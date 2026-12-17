require "spec_helper"
require_relative "../../app/services/financial_planning"

RSpec.describe(FinancialPlanning) do
  describe ".monthly" do
    it "calcula o cenário realista da planilha" do
      result = described_class.monthly(
        mensalistas: 18,
        diarias: 20,
        amistosos: 0,
        players_per_side: 6,
        monthly_fee: 35,
        daily_fee: 15,
        friendly_fee: 15,
        rent: 650,
        months_per_quarter: 3,
      )

      expect(result[:revenue]).to(eq(930))
      expect(result[:quarterly_cash]).to(eq(840))
    end

    it "soma o amistoso com os dois times" do
      result = described_class.monthly(
        mensalistas: 18,
        diarias: 20,
        amistosos: 4,
        players_per_side: 6,
        monthly_fee: 35,
        daily_fee: 15,
        friendly_fee: 15,
        rent: 650,
        months_per_quarter: 3,
      )

      expect(result[:revenue]).to(eq(1650))
    end
  end

  describe ".event" do
    it "calcula 5 times com premiação média" do
      result = described_class.event(
        teams: 5,
        line_per_team: 8,
        gk_per_team: 1,
        prize: 240,
        matches_per_event: 10,
        cost_per_match: 80,
        bbq_per_person: 80,
        gk_extra: 80,
        monthly_registration: 50,
        cash_levels: [150],
      )

      expect(result[:people]).to(eq(45))
      expect(result[:cost]).to(eq(5040))
      expect(result[:mensalistas]).to(eq(18))
      expect(result[:diaristas]).to(eq(27))
    end

    it "arredonda 40% como a planilha em 6 times" do
      result = described_class.event(
        teams: 6,
        line_per_team: 8,
        gk_per_team: 1,
        prize: 80,
        matches_per_event: 10,
        cost_per_match: 80,
        bbq_per_person: 80,
        gk_extra: 80,
        monthly_registration: 50,
        cash_levels: [],
      )

      expect(result[:mensalistas]).to(eq(22))
      expect(result[:diaristas]).to(eq(32))
    end
  end

  describe ".single_fee" do
    it "arredonda para cima a taxa única com fundo de 3000" do
      expect(described_class.single_fee(cost: 5040, fund: 3000, people: 45)).to(eq(46))
    end
  end

  describe ".annual" do
    it "calcula o saldo pessimista da planilha" do
      result = described_class.annual(
        monthly_revenue: 660,
        monthly_rent: 650,
        events_per_year: 4,
        event_cost: 4400,
        mensalistas: 10,
        diaristas: 26,
        monthly_registration: 50,
        daily_registration: 100,
      )

      expect(result[:annual_balance]).to(eq(-5080))
      expect(result[:status]).to(eq("Déficit"))
    end
  end
end
