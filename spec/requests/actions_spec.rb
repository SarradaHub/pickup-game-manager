require "rails_helper"

RSpec.describe("Hierarquia de ação, cartões clicáveis e modal destrutivo", type: :request) do
  fixtures :athletes, :person_profiles, :matches, :payments, :expenses, :incomes, :transaction_categories

  let(:page) { response.parsed_body }

  describe "Novo no page_header" do
    {
      "/atletas" => ["Novo atleta", "/athletes/new"],
      "/pagamentos" => ["Registrar pagamento", "/payments/new"],
      "/receitas" => ["Nova receita", "/incomes/new"],
      "/despesas" => ["Nova despesa", "/expenses/new"],
      "/matches" => ["Agendar jogo", "/matches/new"],
    }.each do |path, (label, href)|
      it "#{path} tem um único primário sólido no cabeçalho, largura total no mobile" do
        get path

        header_link = page.at_css("main header a[href='#{href}']")
        expect(header_link.text.strip).to(eq(label))
        expect(header_link["class"]).to(include("bg-secondary-600", "w-full", "sm:w-auto", "min-h-[44px]"))
        expect(header_link.at_css("i[aria-hidden='true'].fa-fw")).to(be_present)
        expect(page.css("main a[href='#{href}']").count { |a| a["class"].to_s.include?("bg-secondary-600") }).to(eq(1))
      end
    end
  end

  describe "atalhos do Painel" do
    before { get root_path }

    it "oferece os 4 fluxos em grade de 2 colunas no mobile" do
      grid = page.at_css("div.grid-cols-2.lg\\:grid-cols-4")
      hrefs = grid.css("a").pluck("href")

      expect(hrefs).to(eq(["/athletes/new", "/payments/new", "/incomes/new", "/expenses/new"]))
      expect(grid["class"]).to(include("gap-3"))
    end

    it "mantém só Registrar pagamento como primário sólido, com título e descrição" do
      links = page.css("div.grid-cols-2.lg\\:grid-cols-4 a")
      solid = links.select { |a| a["class"].include?("bg-secondary-600") }

      expect(solid.map { |a| a.at_css("span.font-semibold").text }).to(eq(["Registrar pagamento"]))
      expect(links).to(all(satisfy { |a| a.css("span.block").size == 2 && a["class"].include?("min-h-[44px]") }))
      expect((links.to_a - solid).pluck("class")).to(all(include("border-gray-300", "bg-white",
                                                                 "hover:border-secondary-600")))
    end
  end

  describe "cartões clicáveis" do
    it "o cartão inteiro abre o registro e Editar fica acima do link esticado" do
      get atletas_path

      card = page.at_css("ul.md\\:hidden li")
      main_link = card.at_css("a.after\\:absolute")
      edit_link = card.css("a").find { |a| a.text.strip == "Editar" }

      expect(card["class"]).to(include("group", "relative", "cursor-pointer", "hover:border-secondary-300"))
      expect(main_link["class"]).to(include("after:inset-0", "text-blue-600", "focus-visible:ring-secondary-600"))
      expect(edit_link["href"]).to(match(/\/athletes\/[0-9a-f-]{36}\/edit/))
      expect(edit_link["class"]).to(include("relative", "z-10", "min-h-[44px]"))
    end

    it "os jogos viram cartões clicáveis" do
      get matches_path

      expect(page.css("#matches li a.after\\:absolute").size).to(eq(Match.count))
    end
  end

  describe "modal destrutivo" do
    it "fica no layout como alertdialog com Cancelar focado e Confirmar como único vermelho sólido" do
      get atletas_path

      modal = page.at_css("dialog#confirm_modal")
      expect(modal["role"]).to(eq("alertdialog"))
      expect(modal["aria-modal"]).to(eq("true"))
      expect(modal["data-controller"]).to(eq("confirm-modal"))
      expect(modal["data-action"]).to(include("cancel->confirm-modal#cancel"))
      expect(page.at_css("##{modal["aria-labelledby"]}").text).to(eq("Confirmar exclusão"))
      expect(modal["aria-describedby"]).to(eq("confirm_modal_message"))

      cancel = modal.at_css("button[autofocus]")
      expect(cancel.text.strip).to(eq("Cancelar"))
      expect(page.css(".bg-red-600").pluck("data-confirm-modal-target")).to(eq(["confirm"]))
    end

    {
      "atleta" => -> { athlete_path(athletes(:john_doe)) },
      "pagamento" => -> { payment_path(payments(:weekend_payment)) },
      "receita" => -> { income_path(incomes(:daily)) },
      "despesa" => -> { expense_path(expenses(:food)) },
      "jogo" => -> { match_path(matches(:weekend_game)) },
    }.each do |resource, path|
      it "exclusão de #{resource} usa data-turbo-confirm (sem data-confirm)" do
        target = instance_exec(&path)
        get target

        form = page.at_css("form[action='#{target}']:has(input[name='_method'][value='delete'])")
        expect(form["data-turbo-confirm"]).to(be_present)
        expect(form["data-confirm-label"]).to(start_with("Excluir"))
        expect(page.at_css("[data-confirm]")).to(be_nil)
      end
    end

    it "apagar evento planejado e remover custo pedem confirmação" do
      event = PlannedEvent.build_from(FinancialSetting.current, name: "Churras", date: Date.new(2027, 3, 20), teams: 4,
                                                                prize_tier: "medium").tap do |planned|
        planned.build_default_costs(FinancialSetting.current)
        planned.save!
      end
      cost = event.planned_event_costs.first

      get planned_event_path(event)

      expect(page.at_css("form[action='#{planned_event_path(event)}']")["data-turbo-confirm"]).to(include("Churras"))
      cost_form = page.at_css("form#delete_#{ActionView::RecordIdentifier.dom_id(cost)}")
      expect(cost_form["data-turbo-confirm"]).to(start_with("Remover o custo"))
    end
  end
end
