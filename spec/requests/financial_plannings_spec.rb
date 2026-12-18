require "rails_helper"

RSpec.describe("Planejamento", type: :request) do
  include ActiveSupport::Testing::TimeHelpers

  around { |example| travel_to(Date.new(2027, 1, 15)) { example.run } }

  before { [Payment, Income, Expense].each(&:delete_all) }

  describe "GET /planejamento" do
    it "mostra caixa, equilíbrio do aluguel e o aviso sem pagamentos" do
      get planejamento_path

      expect(response).to(be_successful)
      expect(response.body).to(include("Caixa atual", "R$ 0,00"))
      expect(response.body).to(include("Só mensalistas", "19", "44", "13 de cada"))
      expect(response.body).to(include("Sem pagamentos nos últimos 6 meses"))
      expect(response.body).to(include("Nenhum evento futuro"))
      expect(response.body).to(include("Amostra histórica indisponível"))
    end

    it "lista o próximo evento com o status no caixa realista" do
      setting = FinancialSetting.current
      event = PlannedEvent.build_from(setting, name: "Copa de março", date: Date.new(2027, 3, 20), teams: 5,
                                               prize_tier: "medium")
      event.build_default_costs(setting)
      event.save!

      get planejamento_path

      expect(response.body).to(include("Copa de março", "R$ 5.040,00", "Falta de caixa"))
    end
  end

  describe "POST /planejamento/amistosos" do
    it "lança o amistoso no caixa" do
      TransactionCategory.create!(name: "Amistoso")

      expect do
        post(friendly_incomes_path, params: { friendly_income: { date: "2027-01-09", players: 16, fee: 15 } })
      end.to(change(Income, :count).by(1))
      expect(response).to(redirect_to(planejamento_path))
      follow_redirect!
      expect(response.body).to(include("Amistoso lançado com sucesso: R$ 240,00.", "R$ 240,00"))
    end

    it "avisa quando falta a categoria de amistoso" do
      post friendly_incomes_path, params: { friendly_income: { date: "2027-01-09", players: 16, fee: 15 } }
      follow_redirect!

      expect(response.body).to(include("Escolha a categoria de amistoso na configuração"))
      expect(Income.count).to(eq(0))
    end
  end

  describe "configuração" do
    it "salva novos valores" do
      patch financial_setting_path, params: { financial_setting: { rent: 700, monthly_fee: 40 } }

      expect(response).to(redirect_to(planejamento_path))
      expect(FinancialSetting.current).to(have_attributes(rent: 700, monthly_fee: 40))
    end

    it "mostra o erro de um valor inválido" do
      get edit_financial_setting_path
      expect(response.body).to(include("Configuração do planejamento"))

      patch financial_setting_path, params: { financial_setting: { monthly_fee: 0 } }

      expect(response).to(have_http_status(:unprocessable_content))
    end
  end
end
