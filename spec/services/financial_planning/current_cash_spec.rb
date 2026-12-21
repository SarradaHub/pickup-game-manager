require "rails_helper"

RSpec.describe(FinancialPlanning::CurrentCash) do
  fixtures :athletes, :person_profiles, :matches, :transaction_categories, :payments, :incomes, :expenses

  it "soma pagamentos quitados e receitas e subtrai despesas" do
    result = described_class.call

    expect(result[:payments]).to(eq(65))
    expect(result[:incomes]).to(eq(50))
    expect(result[:expenses]).to(eq(1900))
    expect(result[:total]).to(eq(-1785))
  end
end
