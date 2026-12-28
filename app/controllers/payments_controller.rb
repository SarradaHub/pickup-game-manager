class PaymentsController < ApplicationController
  include Listable
  include SyncsDailyCharges

  before_action :set_payment, only: %i(show edit update destroy pay)

  SORTS = {
    "recentes" => { label: "Data (mais recente)", order: { date: :desc, id: :desc } },
    "antigos" => { label: "Data (mais antiga)", order: { date: :asc, id: :asc } },
    "maior_valor" => { label: "Maior valor", order: { amount: :desc } },
  }.freeze

  def index
    scope = Payment.includes(:athlete, :match).left_joins(:athlete)
    scope = scope.where(*ilike(%w(people.name payments.description), search_term)) if search_term
    scope = scope.where(status: filter_value(:status)) if filter_value(:status)
    @payments = paginate(sorted(scope))
    @payment_totals = Payment.totals
  end

  def show; end

  def new
    @payment = Payment.new(status: Catalog.default_manual_payment_status, date: Time.zone.today)
  end

  def edit; end

  def create
    @payment = Payment.new(payment_params)

    respond_to do |format|
      if @payment.save
        format.html { redirect_after_save(@payment, notice: success_message(:create)) }
        format.json { render(:show, status: :created, location: @payment) }
      else
        format.html { render(:new, status: :unprocessable_content) }
        format.json { render(json: @payment.errors, status: :unprocessable_content) }
      end
    end
  end

  def update
    respond_to do |format|
      if @payment.update(payment_params)
        format.html { redirect_after_save(@payment, notice: success_message(:update), status: :see_other) }
        format.json { render(:show, status: :ok, location: @payment) }
      else
        format.html { render(:edit, status: :unprocessable_content) }
        format.json { render(json: @payment.errors, status: :unprocessable_content) }
      end
    end
  end

  def pay
    @payment.update!(status: "paid")

    respond_to do |format|
      format.html { redirect_back_or_to(@payment, notice: "Pagamento marcado como pago.", status: :see_other) }
      format.json { render(:show, status: :ok, location: @payment) }
    end
  end

  def destroy
    @payment.destroy!

    respond_to do |format|
      format.html { redirect_to(payments_path, notice: success_message(:destroy), status: :see_other) }
      format.json { head(:no_content) }
    end
  end

  private

  def list_filters = [{ name: :status, label: "Situação", options: Catalog.options(:payment_statuses) }]

  def list_sorts = SORTS

  def set_payment
    @payment = Payment.find(params.expect(:id))
  end

  def payment_params
    params.expect(payment: %i(date status person_id session_id transaction_category_id description
                              amount))
  end
end
