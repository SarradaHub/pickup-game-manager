require "rails_helper"

RSpec.describe(Catalog) do
  it "expõe as listas e os limites usados pelo app" do
    expect(described_class.keys(:match_statuses)).to(eq(%w(scheduled played cancelled)))
    expect(described_class.label(:payment_statuses, "pending")).to(eq("Pendente"))
    expect(described_class.options(:prize_tiers)).to(include(["Média", "medium"]))
    expect(described_class.requires_description?("other")).to(be(true))
    expect(described_class.limit(:per_page)).to(eq(20))
    expect(described_class.bound(:event_teams)).to(eq(2..12))
    expect(described_class.default_event_cost_labels).to(eq(%w(Arbitragem Churrasco Goleiros Premiação)))
  end
end
