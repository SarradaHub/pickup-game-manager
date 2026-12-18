class CreatePlannedEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :planned_events do |t|
      t.string :name, null: false
      t.date :date, null: false
      t.integer :teams, null: false, default: 5
      t.integer :line_per_team, null: false, default: 8
      t.integer :goalkeepers_per_team, null: false, default: 1
      t.string :prize_tier, null: false, default: "medium"
      t.decimal :monthly_registration, precision: 10, scale: 2, null: false, default: 50
      t.decimal :daily_registration, precision: 10, scale: 2, null: false, default: 100

      t.timestamps
    end
    add_index :planned_events, :date

    create_table :planned_event_costs do |t|
      t.references :planned_event, null: false, foreign_key: true
      t.string :kind, null: false
      t.string :description
      t.integer :quantity, null: false, default: 1
      t.decimal :unit_amount, precision: 10, scale: 2, null: false, default: 0

      t.timestamps
    end
  end
end
