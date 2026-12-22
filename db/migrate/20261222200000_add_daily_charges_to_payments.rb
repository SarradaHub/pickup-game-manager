# Diárias pendentes automáticas: pagamento pode existir sem jogo (dia do cadastro),
# guarda o dia do ciclo cobrado e as dispensas que o admin fez ao excluir uma diária.
class AddDailyChargesToPayments < ActiveRecord::Migration[8.1]
  def change
    change_column_null(:payments, :session_id, true)
    add_column(:payments, :auto_generated, :boolean, null: false, default: false)
    add_column(:payments, :billing_on, :date)
    add_index(:payments, %i(person_id billing_on), unique: true, where: "auto_generated",
                                                   name: "index_payments_on_auto_daily_charge")
    add_index(:payments, %i(person_id date))

    create_table(:payment_waivers) do |t|
      t.uuid(:person_id, null: false)
      t.date(:billing_on, null: false)
      t.timestamps
      t.index(%i(person_id billing_on), unique: true)
    end
    add_foreign_key(:payment_waivers, :people, column: :person_id, on_delete: :cascade)

    add_column(:financial_settings, :daily_charges_started_at, :datetime)

    reversible do |direction|
      direction.up do
        execute("ALTER TABLE payment_waivers ENABLE ROW LEVEL SECURITY")
        execute("UPDATE financial_settings SET daily_charges_started_at = now()")
      end
    end
  end
end
