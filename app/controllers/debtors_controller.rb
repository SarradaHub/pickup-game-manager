class DebtorsController < ApplicationController
  include Listable

  SORTS = {
    "maior_divida" => { label: "Maior dívida", order: Arel.sql("SUM(payments.amount) DESC, athletes.name ASC") },
    "nome" => { label: "Nome (A–Z)", order: { name: :asc } },
  }.freeze

  def index
    scope = Athlete.joins(:payments).merge(Payment.pending).group("athletes.id")
                   .select("athletes.*, COUNT(payments.id) AS pending_count, SUM(payments.amount) AS pending_total")
    scope = scope.where(*ilike(%w(athletes.name athletes.phone), search_term)) if search_term
    @debtors = paginate(sorted(scope))
  end

  private

  def list_sorts = SORTS
end
