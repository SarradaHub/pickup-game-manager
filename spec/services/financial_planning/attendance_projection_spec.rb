require "rails_helper"

RSpec.describe(FinancialPlanning::AttendanceProjection) do
  include ActiveSupport::Testing::TimeHelpers

  let(:setting) do
    FinancialSetting.create!(
      monthly_category: TransactionCategory.find_or_create_by!(name: "Mensal"),
      daily_category: TransactionCategory.find_or_create_by!(name: "Diário"),
      friendly_category: TransactionCategory.find_or_create_by!(name: "Amistoso"),
    )
  end
  let(:match) { Match.create!(date: Date.new(2027, 1, 9), location: "COPM") }
  let(:athletes) do
    Array.new(3) { |index| Athlete.create!(name: "Atleta #{index}", phone: 1000 + index, date_of_birth: "1990-01-01") }
  end

  around { |example| travel_to(Date.new(2027, 1, 15)) { example.run } }

  def monthly = setting.monthly_category
  def daily = setting.daily_category
  def friendly = setting.friendly_category

  def pay(athlete, category, date, status: "paid")
    Payment.create!(athlete: athlete, match: match, transaction_category: category, date: date, amount: 1,
                    status: status)
  end

  context "without payments in the window" do
    it "zera as três projeções" do
      projection = described_class.new(setting: setting)

      expect(projection).to(be_empty)
      expect(projection.scenarios[:realistic].mensalistas).to(eq(0))
      expect(projection.scenarios[:realistic].surplus).to(eq(-650))
    end
  end

  context "with payments in different months" do
    before do
      athletes.each { |athlete| pay(athlete, monthly, Date.new(2026, 12, 5)) }
      2.times { pay(athletes.first, monthly, Date.new(2026, 11, 5)) }
      4.times { pay(athletes.last, daily, Date.new(2026, 11, 12)) }
      pay(athletes.last, daily, Date.new(2026, 10, 12), status: "pending")
      Income.create!(transaction_category: friendly, unit_value: 360, date: Date.new(2026, 12, 20))
    end

    it "usa o pior mês, a média e o melhor mês" do
      projection = described_class.new(setting: setting)

      expect(projection.months.size).to(eq(6))
      expect(projection.scenarios[:pessimistic]).to(have_attributes(mensalistas: 0, diarias: 0, friendly: 0))
      expect(projection.scenarios[:realistic]).to(have_attributes(mensalistas: 1, diarias: 1, friendly: 60))
      expect(projection.scenarios[:optimistic]).to(have_attributes(mensalistas: 3, diarias: 4, friendly: 360))
      expect(projection.scenarios[:optimistic].revenue).to(eq((3 * 35) + (4 * 15) + 360))
    end

    it "inclui o mês atual quando ele já tem pagamento" do
      pay(athletes.first, monthly, Date.new(2027, 1, 10))

      expect(described_class.new(setting: setting).months.size).to(eq(7))
    end

    it "projeta o caixa somando a sobra por mês cheio até a data" do
      projection = described_class.new(setting: setting)
      surplus = projection.scenarios[:optimistic].surplus

      expect(projection.cash_at(Date.new(2027, 4, 20), :optimistic, 1000)).to(eq(1000 + (surplus * 3)))
      expect(projection.cash_at(Date.new(2027, 1, 20), :optimistic, 1000)).to(eq(1000))
    end
  end

  describe ".full_months_between" do
    it "conta só meses completos" do
      expect(described_class.full_months_between(Date.new(2027, 1, 15), Date.new(2027, 4, 14))).to(eq(2))
      expect(described_class.full_months_between(Date.new(2027, 1, 15), Date.new(2026, 12, 1))).to(eq(0))
    end
  end
end
