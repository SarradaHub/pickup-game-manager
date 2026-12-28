class PlannedEventCost < ApplicationRecord
  def self.kind_options
    Catalog.options(:event_cost_kinds)
  end

  belongs_to :planned_event, inverse_of: :planned_event_costs

  validates :kind, inclusion: { in: ->(_cost) { Catalog.keys(:event_cost_kinds) } }
  validates :description, presence: true, if: -> { Catalog.requires_description?(kind) }
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_amount, numericality: { greater_than_or_equal_to: 0 }

  def total
    quantity.to_i * unit_amount.to_d
  end

  def kind_label
    Catalog.label(:event_cost_kinds, kind)
  end
end
