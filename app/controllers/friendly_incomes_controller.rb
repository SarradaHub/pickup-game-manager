class FriendlyIncomesController < ApplicationController
  def create
    form = FriendlyIncomeForm.new(setting: FinancialSetting.current, **friendly_income_params.to_h.symbolize_keys)

    if form.save
      redirect_to(planejamento_path, notice: "Amistoso lançado: #{helpers.brl(form.total)}.", status: :see_other)
    else
      redirect_to(planejamento_path, alert: form.errors.full_messages.to_sentence, status: :see_other)
    end
  end

  private

  def friendly_income_params
    params.expect(friendly_income: %i(date players fee))
  end
end
