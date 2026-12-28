class ExpensesController < ApplicationController
  include Listable

  before_action :set_expense, only: %i(show edit update destroy)

  SORTS = {
    "recentes" => { label: "Data (mais recente)", order: { date: :desc, id: :desc } },
    "antigos" => { label: "Data (mais antiga)", order: { date: :asc, id: :asc } },
    "maior_valor" => { label: "Maior total", order: Arel.sql("unit_value * quantity DESC") },
  }.freeze

  def index
    scope = Expense.all
    scope = scope.where(*ilike(%w(expenses.description expenses.type), search_term)) if search_term
    scope = scope.where(type: filter_value(:tipo)) if filter_value(:tipo)
    @expenses = paginate(sorted(scope))
  end

  def show; end

  def new
    @expense = Expense.new
  end

  def edit; end

  def create
    @expense = Expense.new(expense_params)

    respond_to do |format|
      if @expense.save
        format.html { redirect_after_save(@expense, notice: success_message(:create)) }
        format.json { render(:show, status: :created, location: @expense) }
      else
        format.html { render(:new, status: :unprocessable_content) }
        format.json { render(json: @expense.errors, status: :unprocessable_content) }
      end
    end
  end

  def update
    respond_to do |format|
      if @expense.update(expense_params)
        format.html { redirect_after_save(@expense, notice: success_message(:update), status: :see_other) }
        format.json { render(:show, status: :ok, location: @expense) }
      else
        format.html { render(:edit, status: :unprocessable_content) }
        format.json { render(json: @expense.errors, status: :unprocessable_content) }
      end
    end
  end

  def destroy
    @expense.destroy!

    respond_to do |format|
      format.html { redirect_to(expenses_path, notice: success_message(:destroy), status: :see_other) }
      format.json { head(:no_content) }
    end
  end

  private

  def list_filters
    @list_filters ||= [{ name: :tipo, label: "Tipo",
                         options: Expense.distinct.order(:type).pluck(:type).compact.map { |type| [type, type] } }]
  end

  def list_sorts = SORTS

  def set_expense
    @expense = Expense.find(params.expect(:id))
  end

  def expense_params
    params.expect(expense: %i(type description unit_value quantity date))
  end
end
