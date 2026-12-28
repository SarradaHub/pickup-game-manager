require "csv"

# Exporta todos os lançamentos financeiros, sem os filtros das listas.
class FinanceExport
  HEADER = %w(Tipo Data Descrição Categoria Status Valor_BRL).freeze
  FILENAME = "pickup-game-manager-financeiro.csv".freeze

  def self.csv
    new.csv
  end

  def csv
    CSV.generate do |csv|
      csv << HEADER
      payment_rows.each { |row| csv << row }
      income_rows.each { |row| csv << row }
      expense_rows.each { |row| csv << row }
    end
  end

  private

  def payment_rows
    Payment.includes(:athlete, :transaction_category).order(:date, :id).map do |payment|
      [
        "Pagamento",
        payment.date,
        payment_description(payment),
        payment.transaction_category&.name,
        payment.status_label,
        payment.amount,
      ]
    end
  end

  def income_rows
    Income.includes(:transaction_category).order(:date, :id).map do |income|
      category = income.transaction_category&.name
      ["Receita", income.date, category, category, "Recebido", income.unit_value]
    end
  end

  def expense_rows
    Expense.order(:date, :id).map do |expense|
      ["Despesa", expense.date, expense.description, expense.type, "Pago", -expense.total_value]
    end
  end

  def payment_description(payment)
    [payment.athlete&.name, payment.description.presence].compact.join(" - ")
  end
end
