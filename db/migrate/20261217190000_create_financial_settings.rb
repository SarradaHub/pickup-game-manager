class CreateFinancialSettings < ActiveRecord::Migration[8.0]
  def change
    create_table :financial_settings do |t|
      t.decimal :rent, precision: 10, scale: 2, null: false, default: 650
      t.decimal :monthly_fee, precision: 10, scale: 2, null: false, default: 35
      t.decimal :daily_fee, precision: 10, scale: 2, null: false, default: 15
      t.decimal :friendly_fee, precision: 10, scale: 2, null: false, default: 15
      t.integer :weekend_floor, null: false, default: 15
      t.integer :weekends_per_month, null: false, default: 4
      t.integer :months_per_quarter, null: false, default: 3
      t.decimal :monthly_registration, precision: 10, scale: 2, null: false, default: 50
      t.decimal :daily_registration, precision: 10, scale: 2, null: false, default: 100
      t.decimal :prize_economic, precision: 10, scale: 2, null: false, default: 80
      t.decimal :prize_medium, precision: 10, scale: 2, null: false, default: 240
      t.decimal :prize_maximum, precision: 10, scale: 2, null: false, default: 400
      t.decimal :cost_per_match, precision: 10, scale: 2, null: false, default: 80
      t.integer :matches_per_event, null: false, default: 10
      t.decimal :bbq_per_person, precision: 10, scale: 2, null: false, default: 80
      t.decimal :goalkeeper_extra, precision: 10, scale: 2, null: false, default: 80
      t.integer :line_per_team, null: false, default: 8
      t.integer :goalkeepers_per_team, null: false, default: 1
      t.references :monthly_category, foreign_key: { to_table: :transaction_categories }
      t.references :daily_category, foreign_key: { to_table: :transaction_categories }
      t.references :friendly_category, foreign_key: { to_table: :transaction_categories }

      t.timestamps
    end
  end
end
