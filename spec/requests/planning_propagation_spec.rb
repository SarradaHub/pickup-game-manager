require "rails_helper"

RSpec.describe("Padrões do planejamento propagados", type: :request) do
  fixtures :athletes, :person_profiles, :matches, :payments, :expenses, :incomes, :transaction_categories

  let(:page) { response.parsed_body }

  def text_inputs
    page.css("main input:not([type=hidden]):not([type=submit]), main select, main textarea")
  end

  describe "frame de desconto" do
    let(:event) do
      PlannedEvent.build_from(FinancialSetting.current, name: "Copa", date: Date.new(2027, 3, 20), teams: 4,
                                                        prize_tier: "medium").tap do |planned|
        planned.build_default_costs(FinancialSetting.current)
        planned.save!
      end
    end

    it "GET com mensalista responde 200 com o frame event_budget e o input permanente" do
      get planned_event_path(event), params: { mensalista: "90" }, headers: { "Turbo-Frame" => "event_budget" }

      expect(response).to(have_http_status(:ok))
      expect(page.at_css("turbo-frame#event_budget")).to(be_present)
      input = page.at_css("input#discount_mensalista")
      expect(input["data-turbo-permanent"]).to(be_present)
      expect(input["data-action"]).to(eq("input->planning#submit"))
      expect(page.at_css("form[data-controller='planning']")["data-turbo-frame"]).to(eq("event_budget"))
    end

    it "o formulário do evento é agrupado em seções numeradas na ordem narrativa" do
      get edit_planned_event_path(event)

      expect(page.css("main fieldset legend").map { |legend| legend.text.squish })
        .to(eq(["1. Evento", "2. Formato", "3. Inscrições de referência"]))
      expect(text_inputs.pluck("class")).to(all(include("text-base")))
    end
  end

  it "a configuração do planejamento usa seções numeradas e inputs de 16px" do
    get edit_financial_setting_path

    expect(page.css("main fieldset legend").map { |legend| legend.text.squish })
      .to(eq(["1. Rotina mensal", "2. Evento trimestral", "3. Regras do jogo", "4. Categorias de pagamento e receita"]))
    expect(text_inputs.pluck("class")).to(all(include("text-base", "min-h-[44px]")))
  end

  describe "formulário de receita" do
    it "volta a ter categoria, valor e data com label e text-base" do
      get new_income_path

      %w(transaction_category_id unit_value date).each do |field|
        input = page.at_css("#income_#{field}")
        expect(input).to(be_present)
        expect(page.at_css("label[for='income_#{field}']")).to(be_present)
        expect(input["class"]).to(include("text-base", "min-h-[44px]"))
      end
      expect(page.css("#income_transaction_category_id option").map(&:text)).to(include("daily", "monthly", "Outros"))
    end

    it "cadastra a receita com a origem Outros" do
      get new_income_path
      category = TransactionCategory.find_by!(name: "Outros")

      expect do
        post(incomes_path,
             params: { income: { transaction_category_id: category.id, unit_value: "40", date: "2027-01-10" } })
      end.to(change(Income, :count).by(1))

      expect(Income.order(:id).last.transaction_category).to(eq(category))
    end

    it "cria a receita com os campos restaurados" do
      category = transaction_categories(:daily_transaction)

      expect do
        post(incomes_path,
             params: { income: { transaction_category_id: category.id, unit_value: "120.5", date: "2027-01-10" } })
      end.to(change(Income, :count).by(1))
    end

    it "mostra erro inline com aria-invalid" do
      post incomes_path,
           params: { income: { transaction_category_id: transaction_categories(:daily_transaction).id, unit_value: "",
                               date: "" } }

      input = page.at_css("#income_unit_value")
      expect(input["aria-invalid"]).to(eq("true"))
      expect(page.at_css("##{input["aria-describedby"]}")).to(be_present)
    end
  end

  describe "formulário de despesa" do
    before { get new_expense_path }

    it "volta a ter descrição, tipo, data, quantidade e valor unitário" do
      %w(description type date quantity unit_value).each do |field|
        expect(page.at_css("#expense_#{field}")["class"]).to(include("text-base"))
        expect(page.at_css("label[for='expense_#{field}']")).to(be_present)
      end
    end

    it "liga quantidade × valor à prévia de total via Stimulus" do
      expect(page.at_css("form[data-controller='expense-total']")).to(be_present)
      expect(page.at_css("#expense_quantity")["data-expense-total-target"]).to(eq("quantity"))
      expect(page.at_css("#expense_unit_value")["data-expense-total-target"]).to(eq("unitValue"))
      expect(page.at_css("output[data-expense-total-target='total'][aria-live='polite']")).to(be_present)
    end

    it "cria a despesa" do
      expect do
        post(expenses_path,
             params: { expense: { description: "Coletes", type: "Basic", date: "2027-01-10", quantity: "2",
                                  unit_value: "30" } })
      end.to(change(Expense, :count).by(1))
    end
  end

  it "Painel usa empty state com ícone, frase e primeira ação" do
    [Payment, Income, Expense, AthleteMatch, Athlete, Match].each(&:delete_all)

    get root_path

    expect(response.body).to(include("Nenhum jogo agendado.", "Nenhum lançamento ainda."))
    expect(page.css("section[aria-labelledby='quick-actions-title'] a").map { |link| link.text.squish })
      .to(include("Registrar pagamento", "Lançar despesa", "Cadastrar atleta", "Agendar novo jogo"))
  end
end
