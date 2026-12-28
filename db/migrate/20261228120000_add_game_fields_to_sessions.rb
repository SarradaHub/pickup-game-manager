# Campos da tela de Jogos. A tabela sessions é compartilhada com a Fila de Times,
# que continua inserindo só data e local: as colunas novas aceitam nulo ou têm default.
class AddGameFieldsToSessions < ActiveRecord::Migration[8.1]
  def up
    add_column(:sessions, :title, :text) unless column_exists?(:sessions, :title)
    add_column(:sessions, :starts_at, :time) unless column_exists?(:sessions, :starts_at)
    add_column(:sessions, :capacity, :integer) unless column_exists?(:sessions, :capacity)
    add_column(:sessions, :court_cost, :decimal, precision: 10, scale: 2) unless column_exists?(:sessions, :court_cost)
    add_column(:sessions, :status, :text, null: false, default: "scheduled") unless column_exists?(:sessions, :status)
    add_column(:sessions, :format, :text) unless column_exists?(:sessions, :format)

    add_check_constraint(:sessions, "status IN ('scheduled', 'played', 'cancelled')",
                         name: "sessions_status_check", if_not_exists: true)
    add_check_constraint(:sessions, "capacity IS NULL OR capacity BETWEEN 6 AND 30",
                         name: "sessions_capacity_check", if_not_exists: true)
    add_check_constraint(:sessions, "court_cost IS NULL OR court_cost >= 0",
                         name: "sessions_court_cost_check", if_not_exists: true)

    backfill_existing_games
  end

  def down
    remove_check_constraint(:sessions, name: "sessions_court_cost_check", if_exists: true)
    remove_check_constraint(:sessions, name: "sessions_capacity_check", if_exists: true)
    remove_check_constraint(:sessions, name: "sessions_status_check", if_exists: true)
    %i(format status court_cost capacity starts_at title).each do |column|
      remove_column(:sessions, column) if column_exists?(:sessions, column)
    end
  end

  private

  def backfill_existing_games
    setting = select_one("SELECT weekend_floor, weekends_per_month, rent FROM financial_settings LIMIT 1")
    capacity = setting&.fetch("weekend_floor") || 15
    weekends = setting&.fetch("weekends_per_month").to_i
    weekends = 4 if weekends <= 0
    court_cost = (setting&.fetch("rent") || 650).to_d / weekends

    execute(<<~SQL.squish)
      UPDATE sessions
      SET title = COALESCE(title, location),
          capacity = COALESCE(capacity, #{capacity.to_i}),
          court_cost = COALESCE(court_cost, #{court_cost}),
          status = CASE WHEN played_on < CURRENT_DATE THEN 'played' ELSE 'scheduled' END
      WHERE title IS NULL OR capacity IS NULL OR court_cost IS NULL
    SQL
  end
end
