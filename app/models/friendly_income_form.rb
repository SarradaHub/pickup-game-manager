class FriendlyIncomeForm
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :date, :date
  attribute :players, :integer
  attribute :fee, :decimal

  attr_reader :setting

  validates :date, presence: true
  validates :players, numericality: { only_integer: true, greater_than: 0 }
  validates :fee, numericality: { greater_than: 0 }
  validate :friendly_category_mapped

  def initialize(setting:, **attributes)
    @setting = setting
    super(**attributes)
    self.date ||= Time.zone.today
    self.fee ||= setting.friendly_fee
  end

  def total
    players.to_i * fee.to_d
  end

  def save
    return false unless valid?

    Income.create!(unit_value: total, date: date, transaction_category: setting.friendly_category)
  end

  private

  def friendly_category_mapped
    return if setting.friendly_category

    errors.add(:base, "Escolha a categoria de amistoso na configuração antes de lançar")
  end
end
