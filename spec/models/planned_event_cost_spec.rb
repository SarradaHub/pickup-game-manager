require "rails_helper"

RSpec.describe(PlannedEventCost, type: :model) do
  let(:event) { PlannedEvent.build_from(FinancialSetting.new, name: "Trimestral", date: Date.new(2027, 3, 20)) }

  it "multiplica quantidade pelo valor unitário" do
    cost = described_class.new(planned_event: event, kind: "drinks", quantity: 10, unit_amount: 12.5)

    expect(cost).to(be_valid)
    expect(cost.total).to(eq(125))
    expect(cost.kind_label).to(eq("Bebidas"))
  end

  it "exige descrição quando o tipo é outros" do
    cost = described_class.new(planned_event: event, kind: "other", quantity: 1, unit_amount: 100)

    expect(cost).not_to(be_valid)
    expect(cost.errors).to(include(:description))
  end

  it "recusa tipo desconhecido, quantidade zero e valor negativo" do
    cost = described_class.new(planned_event: event, kind: "fireworks", quantity: 0, unit_amount: -1)

    expect(cost).not_to(be_valid)
    expect(cost.errors).to(include(:kind, :quantity, :unit_amount))
  end
end
