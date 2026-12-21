class Payment < ApplicationRecord
  belongs_to :athlete, foreign_key: :person_id, inverse_of: :payments
  belongs_to :match, foreign_key: :session_id, inverse_of: :payments
  belongs_to :transaction_category

  validates :amount, presence: true
  validates :status, presence: true, inclusion: { in: %w(pending paid) }

  scope :pending, -> { where(status: "pending") }
  scope :paid, -> { where(status: "paid") }

  after_commit :enqueue_payment_event, if: :saved_change_to_status?, on: %i(create update)

  def modality
    transaction_category&.name
  end

  def modality=(value)
    self.transaction_category = TransactionCategory.find_by(name: value)
  end

  private

  def enqueue_payment_event
    return unless status == "paid"

    Events::PublishPaymentReceivedJob.perform_later(id)
  end
end
