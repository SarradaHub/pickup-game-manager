class FinancialPlanning
  class CurrentCash
    def self.call
      payments = Payment.paid.sum(:amount).to_d
      incomes = Income.sum(:unit_value).to_d
      expenses = Expense.sum(Arel.sql("unit_value * quantity")).to_d

      { payments: payments, incomes: incomes, expenses: expenses, total: payments + incomes - expenses }
    end
  end
end
