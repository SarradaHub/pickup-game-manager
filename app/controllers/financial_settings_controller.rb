class FinancialSettingsController < ApplicationController
  before_action :set_setting

  def edit; end

  def update
    if @setting.update(setting_params)
      redirect_to(planejamento_path, notice: success_message, status: :see_other)
    else
      render(:edit, status: :unprocessable_content)
    end
  end

  private

  def set_setting
    @setting = FinancialSetting.current
    @categories = TransactionCategory.order(:name)
  end

  def setting_params
    params.expect(
      financial_setting: [
        *FinancialSetting::MONEY_FIELDS,
        *FinancialSetting::COUNT_FIELDS,
        :match_formats,
        :monthly_category_id, :daily_category_id, :friendly_category_id
      ],
    )
  end
end
