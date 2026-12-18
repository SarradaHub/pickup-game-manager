require "rails_helper"

RSpec.describe(FinancialPlanning::EventBreakEven) do
  let(:setting) { FinancialSetting.new }
  let(:event) { build_event(teams: 5, prize_tier: "medium") }

  def build_event(**attributes)
    PlannedEvent.build_from(setting, name: "Trimestral", date: Date.new(2027, 3, 20), **attributes).tap do |event|
      event.build_default_costs(setting)
    end
  end

  def break_even(cash, target = event)
    described_class.new(event: target, cash: cash)
  end

  it "calcula o evento de 5 times com premiação média" do
    result = break_even(150)

    expect(result.cost).to(eq(5040))
    expect(result.mensalistas).to(eq(18))
    expect(result.diaristas).to(eq(27))
    expect(result.break_even_daily).to(eq(148))
    expect(result.balance).to(eq(-1290))
    expect(result.status).to(eq("Déficit"))
  end

  it "reproduz o déficit de 600 da rotina sem amistosos" do
    expect(break_even(840).balance).to(eq(-600))
  end

  it "reproduz a estratégia M@30 / D@56 com fundo de 3.000" do
    result = break_even(3000)

    expect(result.single_fee).to(eq(46))
    expect(result.simulation(30)).to(include(daily_fee: 56, daily_discount: 44, monthly_discount: 20))
    expect(result.status).to(eq("Desconto viabilizado"))
  end

  it "mostra falta de caixa quando não há fundo e a referência não fecha" do
    result = break_even(0, build_event(teams: 6, prize_tier: "economic"))

    expect(result.mensalistas).to(eq(22))
    expect(result.diaristas).to(eq(32))
    expect(result.status).to(eq("Falta de caixa"))
    expect(result.people_needed).to(eq(71))
    expect(result).not_to(be_within_capacity)
  end

  it "zera as taxas quando o caixa cobre o custo" do
    result = break_even(6000)

    expect(result.shortfall).to(eq(0))
    expect(result.break_even_daily).to(eq(0))
    expect(result.daily_discount).to(eq(100))
    expect(result.single_fee).to(eq(0))
    expect(result.status).to(eq("Superávit"))
  end

  it "não calcula diarista quando não há diaristas" do
    tiny = PlannedEvent.new(teams: 4, line_per_team: 0, goalkeepers_per_team: 0, monthly_registration: 50,
                            daily_registration: 100)

    expect(break_even(0, tiny).break_even_daily).to(be_nil)
    expect(break_even(0, tiny).single_fee).to(be_nil)
  end

  it "soma despesas avulsas no custo" do
    event.planned_event_costs.build(kind: "drinks", description: "Refrigerante", quantity: 10, unit_amount: 12)

    expect(break_even(150).cost).to(eq(5160))
    expect(break_even(150).break_even_daily).to(eq(153))
  end
end
