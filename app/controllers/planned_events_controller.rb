class PlannedEventsController < ApplicationController
  before_action :set_setting
  before_action :set_event, only: %i(show edit update destroy)

  def show
    @outlook = FinancialPlanning::CashOutlook.new(setting: @setting)
    @break_evens = @outlook.columns(@event.date).transform_values do |cash|
      FinancialPlanning::EventBreakEven.new(event: @event, cash: cash)
    end
    @monthly_fee = params[:mensalista].presence || @event.monthly_registration
    @new_cost = PlannedEventCost.new(quantity: 1)
  end

  def new
    @event = PlannedEvent.build_from(@setting, date: params[:date].presence || default_date,
                                               teams: @setting.default_event_teams,
                                               prize_tier: Catalog.default_prize_tier)
    load_matrix
  end

  def edit; end

  def create
    @event = PlannedEvent.build_from(@setting, event_params)
    @event.build_default_costs(@setting)

    if @event.save
      redirect_to(@event, notice: success_message)
    else
      load_matrix
      render(:new, status: :unprocessable_content)
    end
  end

  def update
    if @event.update(event_params)
      redirect_to(@event, notice: success_message, status: :see_other)
    else
      render(:edit, status: :unprocessable_content)
    end
  end

  def destroy
    @event.destroy!
    redirect_to(planejamento_path, notice: success_message, status: :see_other)
  end

  private

  def set_setting
    @setting = FinancialSetting.current
  end

  def set_event
    @event = PlannedEvent.includes(:planned_event_costs).find(params.expect(:id))
  end

  def load_matrix
    outlook = FinancialPlanning::CashOutlook.new(setting: @setting)
    date = @event.date || default_date
    cash_levels = {
      FinancialPlanning::CashOutlook::CURRENT_LABEL => outlook.current,
      "Realista na data" => outlook.realistic(date),
    }
    @matrix = FinancialPlanning::EventMatrix.new(setting: @setting, cash_levels: cash_levels).rows
  end

  def default_date
    Time.zone.today >> @setting.months_per_quarter
  end

  def event_params
    params.expect(
      planned_event: %i(
        name date teams prize_tier line_per_team goalkeepers_per_team monthly_registration daily_registration
      ),
    )
  end
end
