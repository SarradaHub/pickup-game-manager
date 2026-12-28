class Payment < ApplicationRecord
  def self.status_keys
    Catalog.keys(:payment_statuses)
  end

  belongs_to :athlete, foreign_key: :person_id, inverse_of: :payments
  belongs_to :match, foreign_key: :session_id, inverse_of: :payments, optional: true
  belongs_to :transaction_category

  validates :amount, presence: true
  validates :status, presence: true, inclusion: { in: ->(_payment) { Payment.status_keys } }

  scope :pending, -> { where(status: "pending") }
  scope :paid, -> { where(status: "paid") }
  scope :auto_generated, -> { where(auto_generated: true) }

  after_destroy :record_waiver, if: -> { auto_generated? && !destroyed_by_association }
  after_commit :enqueue_payment_event, if: :saved_change_to_status?, on: %i(create update)
  after_commit :sync_daily_charges, if: :monthly_category?

  def self.total_received = paid.sum(:amount)

  def self.total_pending = pending.sum(:amount)

  def self.totals
    sums = group(:status).sum(:amount)
    { received: sums.fetch("paid", 0), pending: sums.fetch("pending", 0) }
  end

  def pending? = status == "pending"

  def paid? = status == "paid"

  def status_label
    Catalog.label(:payment_statuses, status)
  end

  def modality
    transaction_category&.name
  end

  def modality=(value)
    self.transaction_category = TransactionCategory.find_by(name: value)
  end

  private

  def monthly_category?
    monthly_id = FinancialSetting.current.monthly_category_id
    monthly_id.present? && [transaction_category_id, transaction_category_id_before_last_save].include?(monthly_id)
  end

  def record_waiver
    PaymentWaiver.find_or_create_by!(person_id: person_id, billing_on: billing_on || date)
  end

  def enqueue_payment_event
    return unless paid?

    Events::PublishPaymentReceivedJob.perform_later(id)
  end

  def sync_daily_charges
    Payments::SyncPendingDailyPayments.call
  end
end
