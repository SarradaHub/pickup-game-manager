class IncomesController < ApplicationController
  include Listable

  before_action :set_income, only: %i(show edit update destroy)
  before_action :load_income_categories, only: %i(new edit create update)

  SORTS = {
    "recentes" => { label: "Data (mais recente)", order: { date: :desc, id: :desc } },
    "antigos" => { label: "Data (mais antiga)", order: { date: :asc, id: :asc } },
    "maior_valor" => { label: "Maior valor", order: { unit_value: :desc } },
  }.freeze

  def index
    scope = Income.includes(:transaction_category).left_joins(:transaction_category)
    scope = scope.where(*ilike(%w(transaction_categories.name), search_term)) if search_term
    scope = scope.where(transaction_category_id: filter_value(:categoria)) if filter_value(:categoria)
    @incomes = paginate(sorted(scope))
  end

  def show; end

  def new
    @income = Income.new
  end

  def edit; end

  def create
    @income = Income.new(income_params)

    respond_to do |format|
      if @income.save
        format.html { redirect_after_save(@income, notice: success_message(:create)) }
        format.json { render(:show, status: :created, location: @income) }
      else
        format.html { render(:new, status: :unprocessable_content) }
        format.json { render(json: @income.errors, status: :unprocessable_content) }
      end
    end
  end

  def update
    respond_to do |format|
      if @income.update(income_params)
        format.html { redirect_after_save(@income, notice: success_message(:update), status: :see_other) }
        format.json { render(:show, status: :ok, location: @income) }
      else
        format.html { render(:edit, status: :unprocessable_content) }
        format.json { render(json: @income.errors, status: :unprocessable_content) }
      end
    end
  end

  def destroy
    @income.destroy!

    respond_to do |format|
      format.html { redirect_to(incomes_path, notice: success_message(:destroy), status: :see_other) }
      format.json { head(:no_content) }
    end
  end

  private

  def list_filters
    @list_filters ||= [{ name: :categoria, label: "Categoria",
                         options: TransactionCategory.order(:name).pluck(:name, :id) }]
  end

  def list_sorts = SORTS

  def set_income
    @income = Income.find(params.expect(:id))
  end

  def income_params
    params.expect(income: %i(unit_value date transaction_category_id))
  end

  def load_income_categories
    TransactionCategory.find_or_create_by!(name: "Outros")
    @income_categories = TransactionCategory.order(:name).pluck(:name, :id)
  end
end
