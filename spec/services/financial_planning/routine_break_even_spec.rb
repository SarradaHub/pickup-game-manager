require "rails_helper"

RSpec.describe(FinancialPlanning::RoutineBreakEven) do
  subject(:routine) { described_class.new(FinancialSetting.new) }

  let(:scenario) { Struct.new(:mensalistas, :diarias) }

  it "calcula o equilíbrio do aluguel de 650" do
    expect(routine.mensalistas_only).to(eq(19))
    expect(routine.diarias_only).to(eq(44))
    expect(routine.each_kind).to(eq(13))
  end

  it "compara jogadores por fim de semana com o piso de 15" do
    expect(routine.weekend_players(scenario.new(12, 16))).to(eq(16))
    expect(routine.below_floor?(scenario.new(12, 16))).to(be(false))
    expect(routine.below_floor?(scenario.new(10, 9))).to(be(true))
  end
end
