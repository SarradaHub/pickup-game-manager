class AddPlanningRulesToFinancialSettings < ActiveRecord::Migration[8.1]
  def change
    change_table(:financial_settings, bulk: true) do |t|
      t.integer(:mensalista_percent, null: false, default: 40)
      t.integer(:event_teams_min, null: false, default: 4)
      t.integer(:event_teams_max, null: false, default: 6)
      t.integer(:projection_months, null: false, default: 6)
      t.integer(:cash_flow_months, null: false, default: 6)
      t.integer(:cash_flow_years, null: false, default: 3)
      t.integer(:capacity_min, null: false, default: 6)
      t.integer(:capacity_max, null: false, default: 30)
      t.integer(:friendly_teams, null: false, default: 2)
      t.integer(:friendly_players_per_team, null: false, default: 6)
      t.integer(:max_discount_percent, null: false, default: 40)
      t.text(:match_formats, null: false, default: "Society 7×7\nFutsal 5×5\nCampo 11×11")
    end

    add_column(:planned_events, :mensalista_percent, :integer, null: false, default: 40)

    remove_check_constraint(:sessions, name: "sessions_capacity_check")
    add_check_constraint(:sessions, "capacity IS NULL OR capacity > 0", name: "sessions_capacity_check")
  end
end
