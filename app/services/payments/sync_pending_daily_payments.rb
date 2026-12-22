module Payments
  # Gera a diária pendente de cada atleta de linha: uma por dia civil, no dia da rodada
  # ou, sem rodada, no dia do cadastro. Só olha rodadas e cadastros a partir de
  # FinancialSetting#daily_charges_started_at e é idempotente.
  class SyncPendingDailyPayments
    DESCRIPTION = "Diária automática".freeze

    def self.call = new.call

    def self.move_session(match) = new.move_session(match)

    def initialize(setting: FinancialSetting.current)
      @setting = setting
    end

    def call
      return unless enabled?

      Payment.transaction do
        cancel_charges_covered_by_monthly
        link_charges_to_sessions
        create_charges
      end
    end

    def move_session(match)
      return unless enabled?

      day = match.played_on
      match.payments.auto_generated.pending.find_each do |payment|
        if covered?(payment.person_id, day, except: payment.id)
          payment.delete
        else
          payment.update_columns(date: day, billing_on: day, updated_at: Time.current) # rubocop:disable Rails/SkipsModelValidations
        end
      end
    end

    private

    attr_reader :setting

    def enabled?
      setting.daily_category_id.present? && setting.daily_charges_started_at.present?
    end

    def cutoff = setting.daily_charges_started_at

    def monthly_id = setting.monthly_category_id

    def cancel_charges_covered_by_monthly
      return unless monthly_id

      Payment.auto_generated.pending.where(<<~SQL.squish, monthly_id: monthly_id).delete_all
        EXISTS (
          SELECT 1 FROM payments monthly
          WHERE monthly.person_id = payments.person_id
            AND monthly.transaction_category_id = :monthly_id
            AND monthly.status = 'paid'
            AND date_trunc('month', monthly.date) = date_trunc('month', payments.date)
        )
      SQL
    end

    def link_charges_to_sessions
      # rubocop:disable-next Rails/SkipsModelValidations
      Payment.auto_generated.where(session_id: nil).where(date: Match.select(:played_on)).update_all(<<~SQL.squish)
        session_id = (
          SELECT sessions.id FROM sessions
          WHERE sessions.played_on = payments.date
          ORDER BY sessions.created_at, sessions.id
          LIMIT 1
        )
      SQL
    end

    def create_charges
      charges = (session_charges + registration_charges).uniq { |person_id, day, _| [person_id, day] }
      rows = uncovered(charges).map { |person_id, day, session_id| row_for(person_id, day, session_id) }
      Payment.insert_all(rows, unique_by: :index_payments_on_auto_daily_charge) if rows.any? # rubocop:disable Rails/SkipsModelValidations
    end

    def session_charges
      eligible_days = Match.where("created_at >= :cutoff OR updated_at >= :cutoff", cutoff: cutoff)
                           .distinct.pluck(:played_on)
      eligible_days.flat_map do |day|
        line_athletes.select { |athlete| athlete.created_at.to_date <= day }
                     .map { |athlete| [athlete.id, day, first_session_on(day)] }
      end
    end

    def registration_charges
      line_athletes.select { |athlete| athlete.created_at >= cutoff }.map do |athlete|
        day = athlete.created_at.to_date
        [athlete.id, day, first_session_on(day)]
      end
    end

    def line_athletes
      @line_athletes ||= Athlete.where.not(id: Goalkeeper.where(goalkeeper_only: true).select(:person_id))
                                .select(:id, :created_at).to_a
    end

    def first_session_on(day)
      first_sessions[day]
    end

    def first_sessions
      @first_sessions ||= Match.order(:created_at, :id).pluck(:played_on, :id)
                               .each_with_object({}) { |(day, id), first| first[day] ||= id }
    end

    def uncovered(charges)
      return [] if charges.empty?

      blocked = blocked_pairs(charges.map(&:first).uniq, charges.map(&:second).uniq)
      charges.reject do |person_id, day, _|
        blocked[:days].include?([person_id, day]) || blocked[:months].include?([person_id, day.beginning_of_month])
      end
    end

    def covered?(person_id, day, except: nil)
      blocked = blocked_pairs([person_id], [day], except: except)
      blocked[:days].include?([person_id, day]) || blocked[:months].include?([person_id, day.beginning_of_month])
    end

    def blocked_pairs(person_ids, days, except: nil)
      payments = Payment.where(person_id: person_ids).where.not(id: except)
      day_payments = payments.where(date: days).or(payments.auto_generated.where(billing_on: days))
      if monthly_id
        day_payments = day_payments.where("NOT (payments.transaction_category_id = ? AND payments.status = 'pending')",
                                          monthly_id)
      end

      days_blocked = day_payments.pluck(:person_id, :date, :billing_on).flat_map do |person_id, date, billing_on|
        [[person_id, date], [person_id, billing_on]]
      end
      days_blocked += PaymentWaiver.where(person_id: person_ids, billing_on: days).pluck(:person_id, :billing_on)

      { days: days_blocked.to_set, months: monthly_paid_months(person_ids) }
    end

    def monthly_paid_months(person_ids)
      return Set.new unless monthly_id

      Payment.paid.where(transaction_category_id: monthly_id, person_id: person_ids).where.not(date: nil)
             .pluck(:person_id, :date).to_set { |person_id, date| [person_id, date.beginning_of_month] }
    end

    def row_for(person_id, day, session_id)
      {
        person_id: person_id,
        session_id: session_id,
        date: day,
        billing_on: day,
        status: "pending",
        amount: setting.daily_fee.to_f,
        transaction_category_id: setting.daily_category_id,
        description: DESCRIPTION,
        auto_generated: true,
      }
    end
  end
end
