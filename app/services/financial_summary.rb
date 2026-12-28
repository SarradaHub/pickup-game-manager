class FinancialSummary
  def self.period_summary(date_range)
    payments = payment_return(date_range)
    extras = extra_return(date_range)
    payments_value = payment_return_value(payments)
    extras_value = extras.sum(:unit_value)
    income_value = payments_value + extras_value
    expenses_value = expense_return_value(expense_return(date_range))

    {
      income: payments,
      extras: extras,
      payments_value: payments_value,
      extras_value: extras_value,
      income_value: income_value,
      expenses: expense_return(date_range),
      expenses_value: expenses_value,
      profit: income_value - expenses_value,
    }
  end

  def self.extra_return(date_range)
    Income.where(date: date_range)
  end

  def self.payment_return(date_range)
    Payment.where(date: date_range, status: "paid")
  end

  def self.payment_return_value(payments)
    payments.sum(:amount)
  end

  def self.expense_return(date_range)
    Expense.where(date: date_range)
  end

  def self.expense_return_value(expenses)
    expenses.sum do |expense|
      expense.unit_value * expense.quantity
    end
  end

  def self.calculate_profit(date_range)
    period_summary(date_range)[:profit]
  end
end
