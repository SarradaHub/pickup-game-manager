class DebtorsController < ApplicationController
  include Listable
  include SyncsDailyCharges

  SORTS = {
    "maior_divida" => { label: "Maior dívida", order: Arel.sql("SUM(payments.amount) DESC, people.name ASC") },
    "nome" => { label: "Nome (A–Z)", order: { name: :asc } },
  }.freeze

  def settle
    athlete = Athlete.find(params.expect(:id))
    pending = athlete.payments.pending
    count = pending.count
    total = pending.sum(:amount)
    pending.find_each { |payment| payment.update!(status: "paid") }

    notice = "Quitado #{helpers.format_brl_text(total)} referente a #{count} pendência(s) de #{athlete.name}."
    redirect_back_or_to(devedores_path, notice: notice, status: :see_other)
  end

  def index
    scope = Athlete.joins(:payments).merge(Payment.pending).group("people.id").preload(:person_profile)
                   .select("people.*, COUNT(payments.id) AS pending_count, SUM(payments.amount) AS pending_total")
    if search_term
      scope = scope.left_joins(:person_profile).where(*ilike(%w(people.name person_profiles.phone), search_term))
    end
    @debtors = paginate(sorted(scope))
    @payment_totals = Payment.totals
  end

  private

  def list_sorts = SORTS
end
