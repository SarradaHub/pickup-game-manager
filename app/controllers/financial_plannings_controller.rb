class FinancialPlanningsController < ApplicationController
  def show
    @inputs = FinancialPlanning.from_params(request.query_parameters)
    @monthly = FinancialPlanning.monthly(
      mensalistas: @inputs[:mensalistas],
      diarias: @inputs[:diarias],
      amistosos: @inputs[:amistosos],
      players_per_side: @inputs[:players_per_side],
      monthly_fee: @inputs[:monthly_fee],
      daily_fee: @inputs[:daily_fee],
      friendly_fee: @inputs[:friendly_fee],
      rent: @inputs[:rent],
      months_per_quarter: @inputs[:months_per_quarter],
    )
    @event = FinancialPlanning.event(
      teams: @inputs[:teams],
      line_per_team: @inputs[:line_per_team],
      gk_per_team: @inputs[:gk_per_team],
      prize: @inputs[:prize],
      matches_per_event: @inputs[:matches_per_event],
      cost_per_match: @inputs[:cost_per_match],
      bbq_per_person: @inputs[:bbq_per_person],
      gk_extra: @inputs[:gk_extra],
      monthly_registration: @inputs[:monthly_registration],
      cash_levels: @inputs[:cash_levels],
    )
    @single_fee = FinancialPlanning.single_fee(
      cost: @event[:cost],
      fund: @inputs[:single_fund],
      people: @event[:people],
    )
    @annual = FinancialPlanning.annual(
      monthly_revenue: @inputs[:annual_monthly_revenue],
      monthly_rent: @inputs[:annual_rent],
      events_per_year: @inputs[:events_per_year],
      event_cost: @inputs[:annual_event_cost],
      mensalistas: @inputs[:annual_mensalistas],
      diaristas: @inputs[:annual_diaristas],
      monthly_registration: @inputs[:annual_monthly_registration],
      daily_registration: @inputs[:annual_daily_registration],
    )
    @sample = Patron::AttendanceSample.fetch
  end
end
