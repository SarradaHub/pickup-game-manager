require "rails_helper"

RSpec.describe("Eventos planejados", type: :request) do
  include ActiveSupport::Testing::TimeHelpers

  around { |example| travel_to(Date.new(2027, 1, 15)) { example.run } }

  before { [Payment, Income, Expense].each(&:delete_all) }

  let(:setting) { FinancialSetting.current }
  let(:event) do
    PlannedEvent.build_from(setting, name: "Copa de março", date: Date.new(2027, 3, 20), teams: 5,
                                     prize_tier: "medium").tap do |planned|
      planned.build_default_costs(setting)
      planned.save!
    end
  end

  it "mostra a matriz de formatos no novo evento" do
    get new_planned_event_path

    expect(response).to(be_successful)
    expect(response.body).to(include("Comparação de formatos", "R$ 4.080,00", "R$ 6.000,00"))
  end

  it "cria o evento com as despesas padrão" do
    expect do
      post(planned_events_path, params: {
             planned_event: { name: "Copa", date: "2027-04-10", teams: 4, prize_tier: "maximum" },
           })
    end.to(change(PlannedEvent, :count).by(1))

    created = PlannedEvent.last
    expect(response).to(redirect_to(created))
    expect(created.planned_event_costs.count).to(eq(4))
    expect(created.total_cost).to(eq(4400))
  end

  it "devolve o formulário quando o evento é inválido" do
    post planned_events_path, params: { planned_event: { name: "", date: "", teams: 9, prize_tier: "medium" } }

    expect(response).to(have_http_status(:unprocessable_content))
  end

  it "mostra equilíbrio nas quatro colunas de caixa e o desconto simulado" do
    Income.create!(transaction_category: TransactionCategory.find_or_create_by!(name: "Amistoso"), unit_value: 3000,
                   date: Date.new(2027, 1, 9))

    get planned_event_path(event, mensalista: 30)

    expect(response).to(be_successful)
    expect(response.body).to(include("Caixa atual", "Pessimista", "Realista", "Otimista"))
    expect(response.body).to(include("R$ 5.040,00", "18 / 27", "R$ 46,00"))
    expect(response.body).to(include("Simular desconto", "R$ 56,00", "R$ 44,00", "R$ 20,00"))
  end

  it "atualiza e apaga o evento" do
    patch planned_event_path(event), params: { planned_event: { teams: 6 } }
    expect(event.reload.teams).to(eq(6))
    follow_redirect!
    expect(response.body).to(include("Churrasco ou goleiros não batem"))

    expect { delete(planned_event_path(event)) }.to(change(PlannedEvent, :count).by(-1))
    expect(response).to(redirect_to(planejamento_path))
  end

  describe "despesas do evento" do
    it "adiciona uma despesa avulsa e recalcula a diarista" do
      post planned_event_planned_event_costs_path(event), params: {
        planned_event_cost: { kind: "drinks", description: "Refrigerante 2L", quantity: 10, unit_amount: 12 },
      }
      follow_redirect!

      expect(event.reload.total_cost).to(eq(5160))
      expect(response.body).to(include("Refrigerante 2L", "Despesa adicionada com sucesso.", "R$ 5.160,00",
                                       "R$ 158,00"))
    end

    it "explica o erro de uma despesa inválida" do
      post planned_event_planned_event_costs_path(event), params: {
        planned_event_cost: { kind: "other", description: "", quantity: 1, unit_amount: 50 },
      }
      follow_redirect!

      expect(response.body).to(include("Descrição não pode ficar em branco"))
      expect(event.reload.planned_event_costs.count).to(eq(4))
    end

    it "edita e remove uma despesa" do
      prize = event.planned_event_costs.find_by(kind: "prize")

      patch planned_event_planned_event_cost_path(event, prize), params: { planned_event_cost: { unit_amount: 400 } }
      expect(event.reload.total_cost).to(eq(5200))

      delete planned_event_planned_event_cost_path(event, prize)
      expect(event.reload.total_cost).to(eq(4800))
    end
  end
end
