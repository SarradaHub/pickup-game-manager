require "rails_helper"
# rubocop:disable Rails/SkipsModelValidations

RSpec.describe("Listas com busca, filtro, ordenação e paginação", type: :request) do
  fixtures :transaction_categories, :athletes, :matches, :payments, :incomes, :expenses

  def page
    Nokogiri::HTML(response.body)
  end

  def frame(id)
    page.at_css("turbo-frame##{id}")
  end

  def row_texts(id)
    frame(id).css("table tbody tr").map { |row| row.css("td").first.text.strip }
  end

  describe "contrato comum às 5 listas" do
    {
      "/atletas" => "athletes_list", "/pagamentos" => "payments_list", "/receitas" => "incomes_list",
      "/despesas" => "expenses_list", "/devedores" => "debtors_list"
    }.each do |path, frame_id|
      it "#{path} tem toolbar de busca apontando para o frame #{frame_id}" do
        get path
        form = page.at_css("form[role='search']")

        expect(form["data-turbo-frame"]).to(eq(frame_id))
        expect(form["data-turbo-action"]).to(eq("advance"))
        expect(form["method"]).to(eq("get"))
        expect(form.at_css("input[type='search'][name='q']")["data-action"]).to(eq("input->filter-form#queue"))
        expect(form.css("select").size).to(be <= 3)
      end

      it "#{path} usa text-base nos campos para evitar zoom no celular" do
        get path

        page.css("form[role='search'] input[type='search'], form[role='search'] select").each do |field|
          expect(field["class"]).to(include("text-base"))
        end
      end

      it "#{path} envolve resultados e contador num frame que navega para fora" do
        get path

        expect(frame(frame_id)["target"]).to(eq("_top"))
        expect(frame(frame_id).text).to(match(/Exibindo \d+–\d+ de \d+|Nenhum resultado/))
      end

      it "#{path} responde só o frame, sem a barra, numa requisição do Turbo Frame" do
        get path, headers: { "Turbo-Frame" => frame_id }

        expect(frame(frame_id)).to(be_present)
        expect(page.at_css('nav[aria-label="Navegação principal"]')).to(be_nil)
      end
    end
  end

  describe "atletas" do
    it "busca por nome sem diferenciar maiúsculas" do
      get atletas_path, params: { q: "jane" }

      expect(row_texts("athletes_list")).to(eq(["Jane Smith"]))
      expect(frame("athletes_list").text).to(include("Busca: “jane”", "Limpar filtros"))
    end

    it "filtra quem tem pendência e quem está em dia" do
      get atletas_path, params: { situacao: "pendente" }
      expect(row_texts("athletes_list")).to(eq(["Mike Johnson"]))

      get atletas_path, params: { situacao: "em_dia" }
      expect(row_texts("athletes_list")).not_to(include("Mike Johnson"))
    end

    it "ignora valores de filtro desconhecidos" do
      get atletas_path, params: { situacao: "'; DROP TABLE athletes; --" }

      expect(row_texts("athletes_list").size).to(eq(4))
    end

    it "ordena por nome por padrão" do
      get atletas_path

      expect(row_texts("athletes_list")).to(eq(row_texts("athletes_list").sort))
    end

    it "pagina em 20 com Anterior/Próxima e página atual destacada" do
      Athlete.insert_all(Array.new(21) do |i|
        { name: "Zé #{i.to_s.rjust(2, "0")}", phone: 1_000 + i, date_of_birth: "2000-01-01" }
      end)

      get atletas_path
      expect(row_texts("athletes_list").size).to(eq(20))
      expect(frame("athletes_list").text).to(include("Exibindo 1–20 de 25"))

      nav = page.at_css('nav[aria-label="Paginação"]')
      expect(nav.at_css("[aria-current='page']")["class"]).to(include("bg-secondary-600", "text-white", "min-h-[44px]",
                                                                      "min-w-[44px]"))
      next_link = nav.at_css("a[rel='next']")
      expect(next_link["href"]).to(include("page=2"))
      expect(next_link["data-turbo-frame"]).to(eq("athletes_list"))
      expect(next_link["class"]).to(include("min-h-[44px]", "min-w-[44px]"))

      get atletas_path, params: { page: 2 }
      expect(row_texts("athletes_list").size).to(eq(5))
      expect(page.at_css('nav[aria-label="Paginação"] a[rel="prev"]')).to(be_present)
    end

    it "mantém a busca no link de paginação" do
      Athlete.insert_all(Array.new(21) { |i| { name: "Busca #{i}", phone: 2_000 + i, date_of_birth: "2000-01-01" } })

      get atletas_path, params: { q: "Busca" }

      expect(page.at_css("a[rel='next']")["href"]).to(include("q=Busca", "page=2"))
    end

    it "mostra estado vazio de filtro, diferente do estado sem cadastro" do
      get atletas_path, params: { q: "ninguém com esse nome" }

      expect(frame("athletes_list").text).to(include("Nenhum atleta corresponde aos filtros."))
    end
  end

  describe "pagamentos" do
    it "filtra por situação e mostra o badge em texto" do
      get pagamentos_path, params: { status: "pending" }

      expect(frame("payments_list").css("tbody tr").size).to(eq(1))
      expect(frame("payments_list").at_css("tbody").text).to(include("Mike Johnson", "Pendente"))
    end

    it "busca pelo nome do atleta ou pela descrição" do
      get pagamentos_path, params: { q: "monthly subscription" }
      expect(frame("payments_list").at_css("tbody").text).to(include("Jane Smith"))

      get pagamentos_path, params: { q: "Jane" }
      expect(frame("payments_list").css("tbody tr").size).to(eq(1))
    end

    it "ordena por maior valor" do
      get pagamentos_path, params: { sort: "maior_valor" }
      values = frame("payments_list").css("tbody tr td:last-child").map do |td|
        td.text.delete("^0-9,").tr(",", ".").to_f
      end

      expect(values).to(eq(values.sort.reverse))
    end
  end

  describe "receitas e despesas" do
    it "filtra receitas pela categoria" do
      get receitas_path, params: { categoria: transaction_categories(:monthly_transaction).id }

      expect(frame("incomes_list").css("tbody tr")).to(all(satisfy { |row| row.text.include?("monthly") }))
    end

    it "busca despesas por descrição" do
      get despesas_path, params: { q: "balls" }

      expect(frame("expenses_list").css("tbody tr").map do |row|
        row.css("td")[1].text.strip
      end).to(eq(["Football balls"]))
    end

    it "ordena despesas pelo maior total" do
      get despesas_path, params: { sort: "maior_valor" }
      totals = frame("expenses_list").css("tbody tr td:last-child").map do |td|
        td.text.delete("^0-9,").tr(",", ".").to_f
      end

      expect(totals).to(eq(totals.sort.reverse))
    end
  end

  describe "devedores" do
    it "lista só quem deve, com total em aberto em vermelho" do
      get devedores_path

      body = frame("debtors_list").at_css("tbody")
      expect(body.css("tr").size).to(eq(1))
      expect(body.text).to(include("Mike Johnson", "R$ 15,00", "1 pendente"))
      expect(body.at_css(".text-red-700")).to(be_present)
    end

    it "busca entre os devedores" do
      get devedores_path, params: { q: "jane" }

      expect(frame("debtors_list").text).to(include("Nenhum devedor corresponde à busca."))
    end
  end

  it "o painel leva para /devedores em vez da lista de atletas" do
    Athlete.find_each do |athlete|
      Payment.create!(athlete: athlete, match: matches(:weekend_game), status: "pending", amount: 10,
                      date: "2025-10-01", transaction_category: transaction_categories(:daily_transaction))
    end
    Athlete.insert_all(Array.new(10) { |i| { name: "Devedor #{i}", phone: 3_000 + i, date_of_birth: "2000-01-01" } })
    Athlete.where("name LIKE 'Devedor%'").find_each do |athlete|
      Payment.create!(athlete: athlete, match: matches(:weekend_game), status: "pending", amount: 10,
                      date: "2025-10-01", transaction_category: transaction_categories(:daily_transaction))
    end

    get root_path

    expect(page.at_xpath("//a[normalize-space()='Ver todos os devedores']")["href"]).to(eq("/devedores"))
  end
end
# rubocop:enable Rails/SkipsModelValidations
