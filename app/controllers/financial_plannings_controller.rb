class FinancialPlanningsController < ApplicationController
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
    @history = FinancialPlanning::MonthlyHistory.rows(months: @setting.projection_months)
    @categories = TransactionCategory.order(:name)
    load_simulator
  end

  private

  def load_simulator
    @future_events = @events.to_a
    @simulator_event = @future_events.find { |event| event.id.to_s == params[:evento].to_s } || @future_events.first
    @discount_percent = params[:desconto].to_i.clamp(0, @setting.max_discount_percent)
    return unless @simulator_event

    cash = @outlook.realistic(@simulator_event.date)
    @simulator = FinancialPlanning::EventBreakEven.new(event: @simulator_event, cash: cash)
    @simulation = @simulator.simulation(discounted_monthly_fee)
    @event_result = simulated_collection - @simulator.cost
    @cash_after_event = @outlook.current + @event_result
  end

  def discounted_monthly_fee
    reference = @simulator_event.monthly_registration.to_d
    (reference * (100 - @discount_percent) / 100).round(2)
  end

  def simulated_collection
    (@simulator.mensalistas * @simulation[:monthly_fee]) +
      (@simulator.diaristas * @simulation[:daily_fee].to_d)
  end

  def recent_friendlies
    return Income.none unless @setting.friendly_category_id

    Income.where(transaction_category_id: @setting.friendly_category_id)
          .order(date: :desc, id: :desc)
          .limit(Catalog.limit(:recent_friendlies))
  end
end
