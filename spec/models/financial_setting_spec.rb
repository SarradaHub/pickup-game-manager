require "rails_helper"

RSpec.describe(FinancialSetting, type: :model) do
  describe ".current" do
    it "cria a configuração com os valores da planilha" do
      setting = described_class.current

      expect(setting).to(be_persisted)
      expect(setting).to(have_attributes(rent: 650, monthly_fee: 35, daily_fee: 15, friendly_fee: 15,
                                         weekend_floor: 15, monthly_registration: 50, daily_registration: 100))
      expect([setting.prize_economic, setting.prize_medium, setting.prize_maximum]).to(eq([80, 240, 400]))
    end

    it "devolve sempre o mesmo registro" do
      first = described_class.current

      expect(described_class.current).to(eq(first))
      expect(described_class.count).to(eq(1))
    end

    it "acha as categorias pelo nome do seed, antes do nome dos testes" do
      monthly = TransactionCategory.create!(name: "Mensal")
      daily = TransactionCategory.create!(name: "Diário")
      friendly = TransactionCategory.create!(name: "Amistoso")

      expect(described_class.current).to(have_attributes(monthly_category: monthly, daily_category: daily,
                                                         friendly_category: friendly))
    end

    it "não troca uma categoria já escolhida" do
      chosen = TransactionCategory.create!(name: "Mensalidade 2027")
      described_class.create!(monthly_category: chosen)
      TransactionCategory.create!(name: "Mensal")

      expect(described_class.current.monthly_category).to(eq(chosen))
    end
  end

  describe "validations" do
    it "recusa valores negativos e mensalidade zero" do
      setting = described_class.new(rent: -1, monthly_fee: 0, line_per_team: 0)

      expect(setting).not_to(be_valid)
      expect(setting.errors).to(include(:rent, :monthly_fee, :line_per_team))
    end
  end

  describe "#prize_for" do
    it "lê a faixa de premiação" do
      expect(described_class.new.prize_for("medium")).to(eq(240))
    end
  end
end
