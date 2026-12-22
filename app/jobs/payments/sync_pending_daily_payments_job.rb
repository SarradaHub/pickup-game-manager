module Payments
  class SyncPendingDailyPaymentsJob < ApplicationJob
    queue_as :default

    def perform
      SyncPendingDailyPayments.call
    end
  end
end
