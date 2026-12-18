class PlannedEventCost < ApplicationRecord
  KINDS = {
    "referee" => "Arbitragem",
    "barbecue" => "Churrasco",
    "goalkeepers" => "Goleiros",
    "prize" => "Premiação",
    "drinks" => "Bebidas",
    "food" => "Comidas",
    "show" => "Show",
    "vests" => "Coletes",
    "equipment" => "Material",
    "other" => "Outros",
  }.freeze

  belongs_to :planned_event, inverse_of: :planned_event_costs

  validates :kind, inclusion: { in: KINDS.keys }
  validates :description, presence: true, if: -> { kind == "other" }
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_amount, numericality: { greater_than_or_equal_to: 0 }

  def total
    quantity.to_i * unit_amount.to_d
  end

  def kind_label
    KINDS.fetch(kind, kind)
  end
end
