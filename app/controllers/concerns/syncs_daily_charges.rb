# Telas que mostram pendências sincronizam as diárias antes, porque o patron-team
# cadastra atletas e rodadas direto no banco.
module SyncsDailyCharges
  extend ActiveSupport::Concern

  included do
    before_action -> { Payments::SyncPendingDailyPayments.call }, if: -> { action_name == "index" }
  end
end
