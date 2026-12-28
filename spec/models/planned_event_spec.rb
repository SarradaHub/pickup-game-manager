require "rails_helper"

RSpec.describe(PlannedEvent, type: :model) do
  let(:setting) { FinancialSetting.new }

  def build_event(**attributes)
    described_class.build_from(setting, name: "Trimestral", date: Date.new(2027, 3, 20), teams: 5,
                                        prize_tier: "medium", **attributes)
  end

  describe ".build_from" do
    it "copia times e inscrições da configuração" do
      event = build_event

      expect(event).to(have_attributes(line_per_team: 8, goalkeepers_per_team: 1, monthly_registration: 50,
                                       daily_registration: 100, mensalista_percent: 40))
      expect(event.people).to(eq(45))
      expect(event.goalkeepers).to(eq(5))
    end
  end

  describe "#build_default_costs" do
    it "gera arbitragem, churrasco, goleiros e premiação da planilha" do
      event = build_event
      event.build_default_costs(setting)

      lines = event.planned_event_costs.map { |cost| [cost.kind, cost.quantity, cost.unit_amount] }

      expect(lines).to(eq([["referee", 10, 80], ["barbecue", 45, 80], ["goalkeepers", 5, 80], ["prize", 1, 240]]))
      expect(event.total_cost).to(eq(5040))
      expect(event).not_to(be_headcount_mismatch)
    end

    it "não cria linha de goleiro sem goleiros" do
      event = build_event(goalkeepers_per_team: 0)
      event.build_default_costs(setting)

      expect(event.planned_event_costs.map(&:kind)).not_to(include("goalkeepers"))
    end
  end

  describe "#headcount_mismatch?" do
    it "avisa quando os times mudam depois das despesas" do
      event = build_event
      event.build_default_costs(setting)
      event.teams = 6

      expect(event).to(be_headcount_mismatch)
    end
  end

  describe "validations" do
    it "exige nome, data e times dentro da faixa configurada" do
      event = described_class.new(teams: 7, prize_tier: "gold")

      expect(event).not_to(be_valid)
      expect(event.errors).to(include(:name, :date, :teams, :prize_tier))
    end
  end

  describe ".upcoming" do
    it "lista só eventos de hoje em diante, por data" do
      later = build_event(date: Date.current + 60).tap(&:save!)
      sooner = build_event(date: Date.current + 10).tap(&:save!)
      build_event(date: Date.current - 1).save!

      expect(described_class.upcoming).to(eq([sooner, later]))
    end
  end
end
