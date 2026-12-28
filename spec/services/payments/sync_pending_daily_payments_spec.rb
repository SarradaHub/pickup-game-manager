require "rails_helper"

RSpec.describe(Payments::SyncPendingDailyPayments) do
  include ActiveSupport::Testing::TimeHelpers

  fixtures :athletes, :matches, :transaction_categories

  let!(:setting) { FinancialSetting.current }
  let(:game_day) { Date.new(2027, 1, 9) }
  let(:fixture_athletes) { %i(john_doe jane_smith mike_johnson sarah_wilson).map { |name| athletes(name) } }

  def auto_charges = Payment.auto_generated

  def payments_in_test_year(athlete) = athlete.payments.where(date: Date.new(2027)..)

  def create_goalkeeper(name)
    Athlete.create!(name: name, goalkeeper: Goalkeeper.new(goalkeeper_only: true))
  end

  def pay_monthly(athlete, on:, status: "paid")
    Payment.create!(athlete: athlete, date: on, status: status, amount: 35,
                    transaction_category: transaction_categories(:monthly_transaction))
  end

  describe "cadastro" do
    it "cria a diária pendente no dia do cadastro quando não há jogo" do
      athlete = Athlete.create!(name: "Novo")

      charge = athlete.payments.sole
      expect(charge).to(have_attributes(status: "pending", amount: 15.0, date: Time.zone.today,
                                        billing_on: Time.zone.today, session_id: nil, auto_generated: true,
                                        transaction_category: transaction_categories(:daily_transaction)))
    end

    it "não cobra quem é só goleiro" do
      expect { create_goalkeeper("Goleiro") }.not_to(change(Payment, :count))
    end

    it "não cobra o dia de cadastro de atletas anteriores ao início das cobranças" do
      described_class.call

      expect(auto_charges).to(be_empty)
    end

    it "liga a diária do cadastro ao jogo criado depois no mesmo dia" do
      athlete = Athlete.create!(name: "Novo")
      match = Match.create!(date: Time.zone.today, location: "Quadra nova")

      expect(athlete.payments.sole.session_id).to(eq(match.id))
    end
  end

  describe "rodada" do
    it "cobra uma diária de cada atleta de linha, inclusive os já cadastrados" do
      goalkeeper = create_goalkeeper("Goleiro")
      match = Match.create!(date: game_day, location: "COPM")

      expect(auto_charges.where(session_id: match.id).pluck(:person_id))
        .to(match_array(fixture_athletes.map(&:id)))
      expect(goalkeeper.payments).to(be_empty)
    end

    it "não duplica a diária com dois jogos no mesmo dia e liga ao primeiro" do
      first = Match.create!(date: game_day, location: "COPM")
      Match.create!(date: game_day, location: "Outra quadra")

      expect(auto_charges.where(billing_on: game_day).count).to(eq(4))
      expect(auto_charges.where(billing_on: game_day).pluck(:session_id).uniq).to(eq([first.id]))
    end

    it "é idempotente" do
      Match.create!(date: game_day, location: "COPM")

      expect { 2.times { described_class.call } }.not_to(change(Payment, :count))
    end

    it "não cobra jogo anterior ao início das cobranças até ele ser atualizado" do
      old_match = travel_to(1.day.ago) { Match.create!(date: game_day, location: "COPM") }
      described_class.call
      expect(auto_charges).to(be_empty)

      old_match.update!(location: "COPM 2")

      expect(auto_charges.where(billing_on: game_day, session_id: old_match.id).count).to(eq(4))
    end

    it "não cobra atleta cadastrado depois da data do jogo" do
      Match.create!(date: Date.new(2026, 1, 3), location: "COPM")
      athlete = Athlete.create!(name: "Recém-chegado")

      expect(athlete.payments.pluck(:billing_on)).to(eq([Time.zone.today]))
    end

    it "não cria a diária quando o atleta já tem pagamento naquela data" do
      Payment.create!(athlete: athletes(:john_doe), date: game_day, status: "paid", amount: 15,
                      transaction_category: transaction_categories(:daily_transaction))

      Match.create!(date: game_day, location: "COPM")

      expect(payments_in_test_year(athletes(:john_doe)).count).to(eq(1))
    end
  end

  describe "mensalidade" do
    it "pula a diária do mês com mensalidade paga e não pula com mensalidade pendente" do
      pay_monthly(athletes(:john_doe), on: game_day.beginning_of_month)
      pay_monthly(athletes(:jane_smith), on: game_day, status: "pending")

      Match.create!(date: game_day, location: "COPM")

      expect(athletes(:john_doe).payments.auto_generated).to(be_empty)
      expect(athletes(:jane_smith).payments.auto_generated.count).to(eq(1))
    end

    it "cancela diárias pendentes quando a mensalidade é paga e as recria se ela volta a pendente" do
      Match.create!(date: game_day, location: "COPM")
      monthly = pay_monthly(athletes(:john_doe), on: game_day, status: "pending")

      monthly.update!(status: "paid")
      expect(athletes(:john_doe).payments.auto_generated).to(be_empty)

      monthly.update!(status: "pending")
      expect(athletes(:john_doe).payments.auto_generated.count).to(eq(1))
    end
  end

  describe "ações do admin" do
    it "grava a dispensa ao excluir uma diária automática e não a recria" do
      Match.create!(date: game_day, location: "COPM")
      charge = athletes(:john_doe).payments.auto_generated.sole

      charge.destroy!
      described_class.call

      expect(payments_in_test_year(athletes(:john_doe))).to(be_empty)
      expect(PaymentWaiver.where(person_id: athletes(:john_doe).id, billing_on: game_day)).to(exist)
    end

    it "não recria a diária no dia original quando o admin muda a data" do
      Match.create!(date: game_day, location: "COPM")
      charge = athletes(:john_doe).payments.auto_generated.sole

      charge.update!(date: game_day + 1)
      described_class.call

      expect(payments_in_test_year(athletes(:john_doe)).pluck(:date)).to(eq([game_day + 1]))
    end
  end

  describe "jogo" do
    it "move as diárias pendentes quando a data muda e mantém as pagas" do
      match = Match.create!(date: game_day, location: "COPM")
      athletes(:jane_smith).payments.auto_generated.sole.update!(status: "paid")

      match.update!(date: game_day + 7)

      expect(athletes(:john_doe).payments.auto_generated.pluck(:date, :billing_on)).to(eq([[game_day + 7] * 2]))
      expect(payments_in_test_year(athletes(:jane_smith)).pluck(:date)).to(contain_exactly(game_day, game_day + 7))
    end

    it "cancela a diária movida para um mês com mensalidade paga" do
      match = Match.create!(date: game_day, location: "COPM")
      pay_monthly(athletes(:john_doe), on: game_day.next_month)

      match.update!(date: game_day.next_month)

      expect(athletes(:john_doe).payments.auto_generated).to(be_empty)
    end

    it "preserva os pagamentos ao excluir o jogo, ligando-os a outro jogo do dia ou a nenhum" do
      first = Match.create!(date: game_day, location: "COPM")
      second = Match.create!(date: game_day, location: "Outra quadra")

      first.destroy!
      expect(auto_charges.where(billing_on: game_day).pluck(:session_id).uniq).to(eq([second.id]))

      second.destroy!
      expect(auto_charges.where(billing_on: game_day).pluck(:session_id).uniq).to(eq([nil]))
      expect(auto_charges.where(billing_on: game_day).count).to(eq(4))
    end
  end

  it "cria a categoria de diária quando ela ainda não existe e cobra a rodada" do
    setting.update!(daily_category: nil)
    TransactionCategory.where(name: %w(Diário daily)).find_each do |category|
      category.update!(name: "categoria-antiga-#{category.id}")
    end

    expect { Match.create!(date: game_day, location: "COPM") }.to(change(Payment.auto_generated, :count).by(4))
    expect(FinancialSetting.current.daily_category.name).to(eq("Diário"))
  end
end
