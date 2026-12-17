require "rails_helper"

RSpec.describe(FinancialPlanning::EventMatrix) do
  it "monta 4 a 6 times nas três faixas com a diarista arredondada para cima" do
    rows = described_class.new(setting: FinancialSetting.new, cash_levels: { "Caixa" => 150 }).rows

    expect(rows.size).to(eq(9))
    expect(rows.first).to(have_attributes(teams: 4, prize_tier: "economic", people: 36, cost: 4080))
    expect(rows.first.daily_by_cash["Caixa"]).to(eq(147))
    expect(rows.last).to(have_attributes(teams: 6, prize_tier: "maximum", people: 54, cost: 6000))
  end
end
