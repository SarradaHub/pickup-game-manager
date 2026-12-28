class DashboardController < ApplicationController
  include SyncsDailyCharges

  def index
    load_quick_stats
    load_recent_activity
    equilibrium_point
    monthly_summary
    yearly_summary
    cash_flow_series
    debtors
    recent_activity
  end

  def equilibrium_point
    @income_types = params[:income_types] || []
    @expenses_types = params[:expenses_types] || []
    @equilibrium_point = EquilibriumPoint.calculate_equilibrium_point_with_details(@income_types, @expenses_types)

    @available_income_types = TransactionCategory.pluck(:name)
    @available_expense_types = Expense.distinct.pluck(:type)

    # Provide metadata for all available options
    @income_types_metadata = EquilibriumPoint.all_income_types_metadata
    @expense_types_metadata = EquilibriumPoint.all_expense_types_metadata
  end

  def calculate_equilibrium
    income_types = params[:income_types] || []
    expenses_types = params[:expenses_types] || []

    result = EquilibriumPoint.calculate_equilibrium_point_with_details(income_types, expenses_types)

    render(json: {
             equilibrium_point: result[:equilibrium_point],
             income_total: result[:income_total],
             expenses_total: result[:expenses_total],
             income_unit_values: result[:income_unit_values],
             expenses_unit_values: result[:expenses_unit_values],
             expenses_by_type: result[:expenses_by_type],
             income_count: result[:income_count],
             expenses_count: result[:expenses_count],
             selected_income_types: income_types,
             selected_expense_types: expenses_types,
           })
  end

  private

  def monthly_summary
    @monthly_summary = FinancialSummary.period_summary(Time.zone.today.all_month)
  end

  def yearly_summary
    @yearly_summary = FinancialSummary.period_summary(Time.zone.today.all_year)
  end

  def load_quick_stats
    @total_athletes = Athlete.count
    @upcoming_matches = Match.where(played_on: Time.zone.today..).order(:played_on).limit(upcoming_matches_limit)
                             .preload(:athlete_matches)
    @pending_payments = Payment.pending.count
    @payment_totals = Payment.totals
    @total_matches = Match.count
    @upcoming_matches_limit = upcoming_matches_limit
  end

  def load_recent_activity
    @recent_payments = Payment.includes(:athlete, :match).order(created_at: :desc).limit(recent_items_limit)
    @recent_expenses = Expense.order(created_at: :desc).limit(recent_items_limit)
    @recent_athletes = Athlete.order(created_at: :desc).limit(recent_items_limit)
    @recent_items_limit = recent_items_limit
  end

  def debtors
    @debtors = Athlete.joins(:payments).merge(Payment.pending).group("people.id")
                      .select("people.*, COUNT(payments.id) AS pending_count, SUM(payments.amount) AS pending_total")
                      .order(Arel.sql("SUM(payments.amount) DESC, people.name ASC"))
    @debtors_display_limit = Catalog.limit(:debtors)
    @debtor_count = Payment.pending.distinct.count(:person_id)
  end

  def upcoming_matches_limit
    Catalog.limit(:upcoming_matches)
  end

  def recent_items_limit
    Catalog.limit(:recent_items)
  end

  def cash_flow_series
    today = Time.zone.today
    setting = FinancialSetting.current
    @monthly_cash_flow = (setting.cash_flow_months - 1).downto(0).map do |offset|
      month = today.beginning_of_month - offset.months
      cash_flow_point("#{I18n.l(month, format: "%b").capitalize}/#{month.year}", month.all_month)
    end
    @yearly_cash_flow = (setting.cash_flow_years - 1).downto(0).map do |offset|
      year = today.year - offset
      label = year == today.year ? "#{year} (até #{I18n.l(today, format: "%b").capitalize})" : year.to_s
      cash_flow_point(label, Date.new(year, 1, 1)..today.end_of_year)
    end
  end

  def cash_flow_point(label, range)
    summary = FinancialSummary.period_summary(range)
    { label: label, income: summary[:income_value], expense: summary[:expenses_value] }
  end

  def recent_activity
    items = recent_payments + recent_incomes + recent_expenses
    @recent_activity = items.sort_by { |item| [item[:date] || Date.new(0), item[:created_at]] }.reverse
                            .first(recent_items_limit)
  end

  def recent_payments
    Payment.paid.includes(:athlete, :transaction_category).order(date: :desc, id: :desc)
           .limit(recent_items_limit).map do |payment|
      { date: payment.date, created_at: payment.created_at, title: "#{payment.athlete&.name} — Pagamento",
        detail: payment.transaction_category&.name, amount: payment.amount, outflow: false }
    end
  end

  def recent_incomes
    Income.includes(:transaction_category).order(date: :desc, id: :desc).limit(recent_items_limit).map do |income|
      { date: income.date, created_at: income.created_at, title: income.transaction_category&.name,
        detail: "Receita extra", amount: income.unit_value, outflow: false }
    end
  end

  def recent_expenses
    Expense.order(date: :desc, id: :desc).limit(recent_items_limit).map do |expense|
      { date: expense.date, created_at: expense.created_at, title: expense.description,
        detail: expense.type, amount: expense.total_value, outflow: true }
    end
  end
end
