class DebtorsController < ApplicationController
  def index
    @debtors = Athlete.where(id: Payment.pending.select(:athlete_id)).order(:name)
  end
end
