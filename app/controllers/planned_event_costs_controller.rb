class PlannedEventCostsController < ApplicationController
  before_action :set_event
  before_action :set_cost, only: %i(update destroy)

  def create
    cost = @event.planned_event_costs.build(cost_params)
    respond_with_result(cost.save, cost, "Despesa adicionada.")
  end

  def update
    respond_with_result(@cost.update(cost_params), @cost, "Despesa atualizada.")
  end

  def destroy
    @cost.destroy!
    redirect_to(@event, notice: "Despesa removida.", status: :see_other)
  end

  private

  def set_event
    @event = PlannedEvent.find(params[:planned_event_id])
  end

  def set_cost
    @cost = @event.planned_event_costs.find(params[:id])
  end

  def respond_with_result(saved, cost, notice)
    if saved
      redirect_to(@event, notice: notice, status: :see_other)
    else
      redirect_to(@event, alert: cost.errors.full_messages.to_sentence, status: :see_other)
    end
  end

  def cost_params
    params.expect(planned_event_cost: %i(kind description quantity unit_amount))
  end
end
