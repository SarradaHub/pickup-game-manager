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
      TransactionCategory.find_or_create_by!(name: "Amistoso")

      expect do
        post(friendly_incomes_path, params: { friendly_income: { date: "2027-01-09", players: 16, fee: 15 } })
      end.to(change(Income, :count).by(1))
      expect(response).to(redirect_to(planejamento_path))
      follow_redirect!
      expect(response.body).to(include("Amistoso lançado com sucesso: R$ 240,00.", "R$ 240,00"))
    end

    it "cria a categoria de amistoso quando ela ainda não existe e lança a receita" do
      expect do
        post(friendly_incomes_path, params: { friendly_income: { date: "2027-01-09", players: 16, fee: 15 } })
      end.to(change(Income, :count).by(1))

      expect(FinancialSetting.current.friendly_category.name).to(eq("Amistoso"))
    end
  end

  describe "configuração" do
    it "salva novos valores" do
      patch financial_setting_path, params: { financial_setting: { rent: 700, monthly_fee: 40 } }

      expect(response).to(redirect_to(planejamento_path))
      expect(FinancialSetting.current).to(have_attributes(rent: 700, monthly_fee: 40))
    end

    it "salva as regras do jogo e usa a nova divisão no evento seguinte" do
      patch financial_setting_path, params: {
        financial_setting: {
          mensalista_percent: 50, event_teams_min: 3, event_teams_max: 3,
          match_formats: "Futsal 5×5\nCampo 11×11", projection_months: 3
        },
      }

      expect(response).to(redirect_to(planejamento_path))
      setting = FinancialSetting.current
      expect(setting).to(have_attributes(mensalista_percent: 50, event_teams_min: 3, projection_months: 3))
      expect(setting.match_format_list).to(eq(["Futsal 5×5", "Campo 11×11"]))

      event = PlannedEvent.build_from(setting, name: "Copa curta", date: Date.new(2027, 3, 20), teams: 3,
                                               prize_tier: "medium")
      event.build_default_costs(setting)
      event.save!

      expect(event.mensalista_percent).to(eq(50))
      expect(FinancialPlanning::EventBreakEven.new(event: event, cash: 0).mensalistas).to(eq(14))

      get planejamento_path
      expect(response.body).to(include("Sem pagamentos nos últimos 3 meses"))
    end

    it "mostra o erro de um valor inválido" do
      get edit_financial_setting_path
      expect(response.body).to(include("Configuração do planejamento"))

      patch financial_setting_path, params: { financial_setting: { monthly_fee: 0 } }

      expect(response).to(have_http_status(:unprocessable_content))
    end
  end
end
