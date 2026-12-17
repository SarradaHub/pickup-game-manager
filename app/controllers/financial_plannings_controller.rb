class FinancialPlanningsController < ApplicationController
  def show
    @inputs = FinancialPlanning.from_params(request.query_parameters)
    @monthly = FinancialPlanning.monthly(@inputs)
    @event = FinancialPlanning.event(@inputs)
    @single_fee = FinancialPlanning.single_fee(
      cost: @event[:cost],
      fund: @inputs[:single_fund],
      people: @event[:people],
    )
    @annual = FinancialPlanning.annual(@inputs)
    @sample = Patron::AttendanceSample.fetch
  end
end
