require "rails_helper"

RSpec.describe("Mensagens de feedback", type: :request) do
  fixtures :transaction_categories, :athletes, :person_profiles, :matches, :payments, :incomes, :expenses

  def banner(role)
    response.parsed_body.at_css("[role='#{role}'][data-controller='flash']")
  end

  describe "sucesso em pt-BR no padrão [Entidade] [ação] com sucesso." do
    it "cria atleta" do
      post athletes_path, params: { athlete: { name: "Rafa", phone: 5_511_999_990_000, date_of_birth: "1990-01-01" } }
      follow_redirect!

      expect(banner("status").text).to(include("Atleta cadastrado com sucesso."))
    end

    it "atualiza atleta" do
      patch athlete_path(athletes(:john_doe)), params: { athlete: { name: "João Silva" } }
      follow_redirect!

      expect(banner("status").text).to(include("Atleta atualizado com sucesso."))
    end

    it "exclui despesa" do
      delete expense_path(expenses(:food))
      follow_redirect!

      expect(banner("status").text).to(include("Despesa excluída com sucesso."))
    end

    it "cria receita, pagamento e jogo com o gênero certo" do
      messages = I18n.t("flash")

      expect(messages[:incomes][:create]).to(eq("Receita registrada com sucesso."))
      expect(messages[:payments][:create]).to(eq("Pagamento registrado com sucesso."))
      expect(messages[:matches][:create]).to(eq("Jogo agendado com sucesso."))
    end

    it "nenhum controller usa mensagem em inglês" do
      messages = I18n.t("flash").values.flat_map(&:values)

      expect(messages).to(all(include("com sucesso")))
      expect(messages.join(" ")).not_to(match(/successfully|was /))
    end
  end

  describe "marcação do banner" do
    before do
      delete expense_path(expenses(:food))
      follow_redirect!
    end

    it "usa role=status, tom verde, fechamento por botão e auto-dismiss de 5s" do
      status = banner("status")

      expect(status["class"].split).to(include("bg-emerald-50", "border-emerald-200", "text-emerald-900"))
      expect(status["data-flash-delay-value"]).to(eq("5000"))
      expect(status.at_css("button[aria-label='Fechar mensagem']")["class"]).to(include("min-h-[44px]"))
    end

    it "não deixa o banner entrar no cache de pré-visualização do Turbo" do
      expect(banner("status").key?("data-turbo-temporary")).to(be(true))
    end

    it "mostra um único banner" do
      expect(response.parsed_body.css("[data-controller='flash']").size).to(eq(1))
    end
  end

  describe "erro" do
    it "usa role=alert, tom vermelho e permanece até ser fechado" do
      TransactionCategory.find_or_create_by!(name: "Amistoso")
      post friendly_incomes_path, params: { friendly_income: { date: "2027-01-09", players: 0, fee: 15 } }
      follow_redirect!
      alert = banner("alert")

      expect(alert["class"].split).to(include("bg-red-50", "border-red-200", "text-red-900"))
      expect(alert.key?("data-flash-delay-value")).to(be(false))
      expect(alert.text).to(include("Jogadores deve ser maior que 0"))
    end
  end

  describe "sem mensagem" do
    it "não renderiza banner" do
      get athletes_path

      expect(response.parsed_body.css("[data-controller='flash']")).to(be_empty)
    end
  end
end
