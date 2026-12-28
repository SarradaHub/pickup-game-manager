require "rails_helper"

RSpec.describe("Layout do protótipo", type: :request) do
  fixtures :transaction_categories, :athletes, :person_profiles, :matches, :athlete_matches, :payments, :incomes,
           :expenses

  def page = response.parsed_body

  describe "CSV" do
    it "exporta todos os lançamentos, ignorando filtros" do
      get finance_export_path

      expect(response).to(be_successful)
      expect(response.headers["Content-Disposition"]).to(include("pickup-game-manager-financeiro.csv"))
      expect(response.body).to(start_with("Tipo,Data,Descrição,Categoria,Status,Valor_BRL"))
      expect(response.body).to(include("Pagamento", "Receita", "Despesa"))
      expect(response.body.lines.size).to(eq(1 + Payment.count + Income.count + Expense.count))
    end
  end

  describe "modal" do
    it "responde o formulário dentro do frame quando o Turbo Frame pede" do
      get new_athlete_path, headers: { "Turbo-Frame" => "form_modal" }

      expect(response).to(be_successful)
      expect(response.body).to(include('turbo-frame id="form_modal"'))
      expect(response.body).to(include("data-form-modal-title=\"Novo atleta\""))
      expect(page.at_css("nav")).to(be_nil)
    end

    it "faz o frame do modal navegar a página inteira depois de salvar" do
      get edit_payment_path(payments(:weekend_payment)), headers: { "Turbo-Frame" => "form_modal" }

      expect(response).to(be_successful)
      expect(page.at_css("turbo-frame#form_modal")["target"]).to(eq("_top"))
    end

    it "mantém o frame vazio do modal apontando para a página inteira" do
      get pagamentos_path

      expect(page.at_css("turbo-frame#form_modal")["target"]).to(eq("_top"))
    end

    it "mantém a página inteira na URL direta" do
      get new_expense_path

      expect(response).to(be_successful)
      expect(page.at_css("h1").text).to(include("Nova Despesa"))
      expect(page.at_css("dialog#form-modal")).to(be_present)
    end

    it "volta para a tela de origem depois de salvar no modal" do
      post athletes_path, params: { from_modal: "1", athlete: { name: "Lia Modal" } },
                          headers: { "HTTP_REFERER" => atletas_url }

      expect(response).to(redirect_to(atletas_url))
      expect(Athlete.find_by(name: "Lia Modal")).to(be_present)
    end
  end

  describe "presença" do
    it "confirma o atleta sem criar pagamento" do
      match = matches(:weekend_game)
      athlete = athletes(:jane_smith)
      expect(match.athlete_matches.find_by(person_id: athlete.id)).to(be_nil)
      payment_count = Payment.count

      expect do
        patch(attendance_match_path(match), params: { athlete_id: athlete.id, jogo: match.id })
      end.to(change(AthleteMatch, :count).by(1))
      expect(Payment.count).to(eq(payment_count))

      expect(response).to(redirect_to(jogos_path(jogo: match.id)))
    end
  end

  describe "campos do jogo" do
    it "grava título, horário, vagas, custo, status e formato" do
      post matches_path, params: { match: {
        title: "Pelada de quinta", date: "2027-04-08", starts_at: "20:00", location: "Arena Norte",
        capacity: 14, court_cost: "180.50", status: "scheduled", format: "Futsal 5×5"
      } }

      match = Match.find_by(location: "Arena Norte")
      expect(response).to(redirect_to(match_path(match)))
      expect(match).to(have_attributes(title: "Pelada de quinta", capacity: 14, status: "scheduled",
                                       format: "Futsal 5×5"))
      expect(match.court_cost).to(eq(180.50))
    end
  end
end
