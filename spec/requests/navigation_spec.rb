require "rails_helper"

RSpec.describe("Navegação persistente", type: :request) do
  fixtures :transaction_categories, :athletes, :person_profiles, :matches, :payments, :incomes, :expenses

  def page
    response.parsed_body
  end

  def main_nav
    page.at_css('nav[aria-label="Navegação principal"]')
  end

  def bottom_nav
    page.at_css('nav[aria-label="Navegação inferior"]')
  end

  def breadcrumb_items
    page.css('nav[aria-label="Caminho de navegação"] li')
  end

  let(:event) do
    setting = FinancialSetting.current
    PlannedEvent.build_from(setting, name: "Copa de março", date: Date.new(2027, 3, 20), teams: 4,
                                     prize_tier: "medium").tap(&:save!)
  end

  describe "barra em todas as rotas" do
    %w(/ /dashboard /atletas /pagamentos /receitas /despesas /devedores /planejamento
       /athletes /payments /incomes /expenses /matches).each do |path|
      it "renderiza a barra principal e a inferior em #{path}" do
        get path

        expect(response).to(be_successful)
        expect(main_nav.css("a").pluck("href")).to(include("/", "/atletas", "/planejamento"))
        expect(main_nav.css("#finance-menu a").pluck("href"))
          .to(eq(%w(/pagamentos /receitas /despesas /devedores)))
        expect(bottom_nav.css("a").pluck("href")).to(eq(%w(/ /jogos /atletas /pagamentos /planejamento)))
      end
    end

    it "usa Turbo Drive padrão nos links da barra" do
      get root_path

      expect(page.css(".app-nav [data-turbo='false']")).to(be_empty)
    end
  end

  describe "item ativo" do
    def current_items(nav)
      nav.css("[aria-current]").to_h { |node| [node.text.squish, node["aria-current"]] }
    end

    it "marca o Painel em /" do
      get root_path

      expect(current_items(main_nav)).to(eq("Painel" => "page"))
      expect(current_items(bottom_nav)).to(eq("Painel" => "page"))
    end

    it "marca Atletas na lista original e no alias" do
      [athletes_path, atletas_path].each do |path|
        get path

        expect(current_items(main_nav)).to(eq("Atletas" => "page"))
      end
    end

    it "marca a seção sem dizer que é a mesma página no detalhe" do
      get athlete_path(athletes(:john_doe))

      expect(current_items(main_nav)).to(eq("Atletas" => "true"))
    end

    it "marca Financeiro e a sub-aba de Receitas em /receitas" do
      get receitas_path

      expect(current_items(main_nav)).to(eq("Financeiro" => "true", "Receitas extras" => "page"))
      expect(current_items(bottom_nav)).to(eq("Financeiro" => "true"))
      tabs = page.at_css('nav[aria-label="Subpáginas financeiras"]')
      expect(tabs.at_css("[aria-current='page']").text).to(include("Receitas"))
    end

    it "marca Planejamento como página em /planejamento e como seção no evento" do
      get planejamento_path
      expect(current_items(main_nav)).to(eq("Planejamento" => "page"))

      get planned_event_path(event)
      expect(current_items(main_nav)).to(eq("Planejamento" => "true"))
    end
  end

  describe "breadcrumb" do
    it "aparece nas páginas de primeiro nível, exceto no Painel" do
      get root_path
      expect(breadcrumb_items).to(be_empty)

      { atletas_path => %w(Painel Atletas), jogos_path => %w(Painel Jogos),
        planejamento_path => %w(Painel Planejamento) }.each do |path, labels|
        get path
        expect(breadcrumb_items.map { |item| item.text.delete("/").squish }).to(eq(labels))
      end

      get pagamentos_path
      expect(breadcrumb_items.map { |item| item.text.delete("/").squish }).to(eq(%w(Painel Financeiro Pagamentos)))
    end

    {
      "novo atleta" => [-> { new_athlete_path }, ["Painel", "Atletas", "Novo atleta"]],
      "detalhe do atleta" => [-> { athlete_path(athletes(:john_doe)) }, ["Painel", "Atletas", "John Doe"]],
      "edição do atleta" => [-> { edit_athlete_path(athletes(:john_doe)) },
                             ["Painel", "Atletas", "John Doe", "Editar"]],
      "edição do pagamento" => [-> { edit_payment_path(payments(:beach_payment)) },
                                ["Painel", "Financeiro", "Pagamentos", "Detalhes do pagamento", "Editar"]],
      "detalhe do jogo" => [-> { match_path(matches(:weekend_game)) }, ["Painel", "Jogos", "Detalhes do jogo"]],
      "nova despesa" => [-> { new_expense_path }, ["Painel", "Financeiro", "Despesas", "Nova despesa"]],
      "configuração" => [-> { edit_financial_setting_path }, %w(Painel Planejamento Configuração)],
    }.each do |name, (path, labels)|
      it "mostra Painel > Seção > Página na #{name}" do
        get instance_exec(&path)

        expect(breadcrumb_items.map { |item| item.text.delete("/").squish }).to(eq(labels))
        expect(breadcrumb_items.first.at_css("a")["href"]).to(eq("/"))
        last = breadcrumb_items.last
        expect(last.at_css("a")).to(be_nil)
        expect(last.at_css('[aria-current="page"]')["class"]).to(include("font-semibold"))
      end
    end

    it "liga o evento ao planejamento" do
      get edit_planned_event_path(event)

      links = breadcrumb_items.filter_map { |item| item.at_css("a")&.[]("href") }
      expect(links).to(eq(["/", planejamento_path, planned_event_path(event)]))
    end
  end

  describe "GET /devedores" do
    it "lista só atletas com pagamento pendente" do
      get devedores_path

      expect(response.body).to(include("Mike Johnson"))
      expect(response.body).not_to(include("John Doe"))
    end
  end
end
