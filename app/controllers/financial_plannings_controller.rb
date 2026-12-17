class FinancialPlanningsController < ApplicationController
  RECENT_FRIENDLIES_LIMIT = 5

  def show
    @setting = FinancialSetting.current
    @outlook = FinancialPlanning::CashOutlook.new(setting: @setting)
    @projection = @outlook.projection
    @routine = FinancialPlanning::RoutineBreakEven.new(@setting)
    @events = PlannedEvent.upcoming.includes(:planned_event_costs)
    @event_break_evens = @events.index_with do |event|
      FinancialPlanning::EventBreakEven.new(event: event, cash: @outlook.realistic(event.date))
    end
    @friendly_income = FriendlyIncomeForm.new(setting: @setting)
    @recent_friendlies = recent_friendlies
    @sample = Patron::AttendanceSample.fetch
  end

  private

  def recent_friendlies
    return Income.none unless @setting.friendly_category_id

    Income.where(transaction_category_id: @setting.friendly_category_id)
          .order(date: :desc, id: :desc)
          .limit(RECENT_FRIENDLIES_LIMIT)
  end
end
