require "rails_helper"

RSpec.describe(FriendlyIncomeForm, type: :model) do
  let(:friendly) { TransactionCategory.find_or_create_by!(name: "Amistoso") }
  let(:setting) { FinancialSetting.create!(friendly_category: friendly) }

  it "grava jogadores vezes valor como receita de amistoso" do
    form = described_class.new(setting: setting, date: Date.new(2027, 1, 9), players: 12)

    expect { form.save }.to(change(Income, :count).by(1))
    expect(Income.last).to(have_attributes(unit_value: 180.0, transaction_category: friendly))
  end

  it "recusa zero jogadores" do
    form = described_class.new(setting: setting, players: 0)

    expect(form.save).to(be(false))
    expect(form.errors).to(include(:players))
  end

  it "pede a categoria de amistoso quando ela não está mapeada" do
    form = described_class.new(setting: FinancialSetting.create!, players: 10)

    expect(form.save).to(be(false))
    expect(form.errors.full_messages).to(include("Escolha a categoria de amistoso na configuração antes de lançar"))
  end
end
