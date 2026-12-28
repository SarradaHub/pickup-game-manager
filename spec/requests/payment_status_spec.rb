require "rails_helper"

RSpec.describe("Situação dos pagamentos e totais", type: :request) do
  include ActionView::Helpers::NumberHelper
  include ApplicationHelper

  fixtures :athletes, :person_profiles, :matches, :payments, :transaction_categories

  let(:pending_payment) { payments(:beach_payment) }

  before { FinancialSetting.current }

  def page = response.parsed_body

  def totals_card(title)
    page.css("section[aria-label='Totais de pagamentos dos atletas'] h3")
        .find { |heading| heading.text.strip == title }&.parent
  end

  describe "totais de recebido e a receber" do
    { "/pagamentos" => "pagamentos", "/devedores" => "devedores" }.each do |path, name|
      it "aparecem em #{name}" do
        get path

        expect(totals_card("Recebido").text).to(include(format_brl_text(Payment.total_received)))
        expect(totals_card("A receber").text).to(include(format_brl_text(Payment.total_pending)))
      end
    end

    it "aparecem no painel" do
      get root_path

      expect(response.body).to(include(format_brl_text(Payment.total_received), format_brl_text(Payment.total_pending)))
    end

    it "somam pagos e pendentes de todos os períodos" do
      expect(Payment.totals).to(eq(received: Payment.paid.sum(:amount), pending: Payment.pending.sum(:amount)))
      expect(Payment.totals[:pending]).to(be_positive)
    end
  end

  describe "marcar como pago" do
    it "atualiza a situação e move o valor de a receber para recebido" do
      received = Payment.total_received
      pending = Payment.total_pending

      patch pay_payment_path(pending_payment), headers: { "HTTP_REFERER" => pagamentos_url }

      expect(response).to(redirect_to(pagamentos_url))
      expect(flash[:notice]).to(eq("Pagamento marcado como pago."))
      expect(pending_payment.reload).to(be_paid)
      expect(Payment.total_received).to(eq(received + pending_payment.amount))
      expect(Payment.total_pending).to(eq(pending - pending_payment.amount))
    end

    it "mostra o botão só para pendentes, na lista e no detalhe" do
      get pagamentos_path

      pay_forms = page.css("form[action$='/pay']")
      expect(pay_forms.pluck("action").uniq).to(eq([pay_payment_path(pending_payment)]))
      expect(pay_forms.first.at_css("button").text.strip).to(eq("Marcar como pago"))

      get payment_path(payments(:weekend_payment))
      expect(page.css("form[action$='/pay']")).to(be_empty)

      get payment_path(pending_payment)
      expect(page.at_css("form[action='#{pay_payment_path(pending_payment)}']")).to(be_present)
    end
  end

  describe "formulário" do
    it "oferece Pago e Pendente e deixa o jogo opcional" do
      get new_payment_path

      expect(page.css("select#payment_status option").map { |option| [option.text, option["value"]] })
        .to(eq([["Pago", "paid"], ["Pendente", "pending"]]))
      game = page.at_css("select#payment_session_id")
      expect(game["required"]).to(be_nil)
      expect(game.at_css("option[value='']").text).to(eq("Sem jogo"))
    end

    it "cadastra pagamento sem jogo" do
      post payments_path, params: { payment: {
        date: "2027-02-01", status: "pending", person_id: athletes(:john_doe).id, session_id: "",
        transaction_category_id: transaction_categories(:daily_transaction).id, amount: 15
      } }

      payment = Payment.order(:created_at).last
      expect(payment.session_id).to(be_nil)
      follow_redirect!
      expect(page.at_css("##{ActionView::RecordIdentifier.dom_id(payment)}").text).to(include("Sem jogo"))
    end
  end

  it "cadastrar atleta gera a diária pendente e ela entra em a receber" do
    pending = Payment.total_pending

    post athletes_path, params: { athlete: { name: "Atleta novo" } }

    charge = Athlete.find_by!(name: "Atleta novo").payments.sole
    expect(charge).to(have_attributes(status: "pending", auto_generated: true, session_id: nil))
    expect(Payment.total_pending).to(eq(pending + charge.amount))
  end

  it "atleta gravado pela Fila de Times entra pendente e só fica em dia depois do pagamento" do
    # Grava como a Fila de Times: direto no banco, sem o callback de cadastro.
    now = Time.current
    Athlete.insert!({ name: "Veio da Fila", joined_at: now, created_at: now, updated_at: now }) # rubocop:disable Rails/SkipsModelValidations
    athlete = Athlete.find_by!(name: "Veio da Fila")

    get atletas_path, params: { q: "Veio da Fila" }

    charge = athlete.payments.sole
    row = page.at_css("##{ActionView::RecordIdentifier.dom_id(athlete, :row)}")
    expect(charge).to(have_attributes(status: "pending", auto_generated: true))
    expect(row.text).to(include(format_brl_text(charge.amount)))
    expect(row.text).not_to(include("Em dia"))

    charge.update!(status: "paid")
    get atletas_path, params: { q: "Veio da Fila" }

    row = page.at_css("##{ActionView::RecordIdentifier.dom_id(athlete, :row)}")
    expect(row.text).to(include("Em dia"))
  end
end
