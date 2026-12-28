require "rails_helper"

RSpec.describe(FinancialSetting, type: :model) do
  describe ".current" do
    it "cria a configuração com os valores da planilha" do
      setting = described_class.current

      expect(setting).to(be_persisted)
      expect(setting).to(have_attributes(rent: 650, monthly_fee: 35, daily_fee: 15, friendly_fee: 15,
                                         weekend_floor: 15, monthly_registration: 50, daily_registration: 100,
                                         mensalista_percent: 40, event_teams_min: 4, event_teams_max: 6,
                                         projection_months: 6, capacity_min: 6, capacity_max: 30,
                                         max_discount_percent: 40))
      expect(setting.match_format_list).to(eq(["Society 7×7", "Futsal 5×5", "Campo 11×11"]))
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

    it "cria as categorias padrão quando o banco compartilhado ainda não tem nenhuma" do
      described_class.delete_all
      TransactionCategory.find_each { |category| category.update!(name: "antiga-#{category.id}") }

      setting = described_class.current

      expect(setting.monthly_category.name).to(eq("Mensal"))
      expect(setting.daily_category.name).to(eq("Diário"))
      expect(setting.friendly_category.name).to(eq("Amistoso"))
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

    it "recusa faixa de times invertida e formato vazio" do
      setting = described_class.new(event_teams_min: 6, event_teams_max: 4, match_formats: "  ")

      expect(setting).not_to(be_valid)
      expect(setting.errors).to(include(:event_teams_max, :match_formats))
    end
  end

  describe "#prize_for" do
    it "lê a faixa de premiação" do
      expect(described_class.new.prize_for("medium")).to(eq(240))
    end
  end
end
