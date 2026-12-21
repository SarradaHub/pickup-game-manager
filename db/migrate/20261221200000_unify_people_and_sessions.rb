# Modelo compartilhado com o patron-team: people, person_profiles, goalkeepers,
# sessions e attendances com UUID. No banco unificado as tabelas já podem existir
# (criadas pela migration do patron-team); aqui elas só são criadas se faltarem.
# rubocop:disable-next Rails/CreateTableWithTimestamps
class UnifyPeopleAndSessions < ActiveRecord::Migration[8.1]
  def up
    create_shared_tables
    copy_legacy_rows
    repoint_payments
    drop_table(:athlete_matches)
    drop_table(:matches)
    drop_table(:athletes)
    remove_column(:people, :legacy_athlete_id)
    create_legacy_views
  end

  def down
    raise(ActiveRecord::IrreversibleMigration)
  end

  private

  def create_shared_tables
    create_people_tables
    create_session_tables
    add_foreign_key(:person_profiles, :people, column: :person_id, on_delete: :cascade, if_not_exists: true)
    add_foreign_key(:goalkeepers, :people, column: :person_id, on_delete: :cascade, if_not_exists: true)
    add_foreign_key(:attendances, :sessions, on_delete: :cascade, if_not_exists: true)
    add_foreign_key(:attendances, :people, column: :person_id, on_delete: :cascade, if_not_exists: true)
  end

  def create_people_tables
    create_table(:people, id: :uuid, if_not_exists: true) do |t|
      t.text(:name, null: false)
      t.timestamptz(:joined_at, null: false, default: -> { "now()" })
      timestamptz_columns(t)
    end

    create_table(:person_profiles, id: :uuid, primary_key: :person_id, default: nil, if_not_exists: true) do |t|
      t.text(:phone)
      t.date(:date_of_birth)
      timestamptz_columns(t)
    end

    create_table(:goalkeepers, id: :uuid, primary_key: :person_id, default: nil, if_not_exists: true) do |t|
      t.boolean(:goalkeeper_only, null: false, default: false)
      t.boolean(:prefer_goalkeeper, null: false, default: false)
      timestamptz_columns(t)
    end
  end

  def create_session_tables
    create_table(:sessions, id: :uuid, if_not_exists: true) do |t|
      t.date(:played_on, null: false)
      t.text(:location, null: false)
      timestamptz_columns(t)
      t.index([:played_on, :location], unique: true, name: "sessions_played_on_location_key")
    end

    create_table(:attendances, id: :uuid, if_not_exists: true) do |t|
      t.uuid(:session_id, null: false)
      t.uuid(:person_id, null: false)
      t.text(:role, null: false, default: "line")
      timestamptz_columns(t)
      t.index([:session_id, :person_id], unique: true, name: "attendances_session_id_person_id_key")
      t.index(:person_id, name: "attendances_person_id_idx")
      t.check_constraint("role IN ('line', 'goalkeeper')", name: "attendances_role_check")
    end
  end

  def timestamptz_columns(table)
    table.timestamptz(:created_at, null: false, default: -> { "now()" })
    table.timestamptz(:updated_at, null: false, default: -> { "now()" })
  end

  def copy_legacy_rows
    copy_legacy_people
    copy_legacy_sessions
  end

  def copy_legacy_people
    add_column(:people, :legacy_athlete_id, :bigint)

    execute(<<~SQL.squish)
      INSERT INTO people (name, joined_at, created_at, updated_at, legacy_athlete_id)
      SELECT coalesce(nullif(trim(name), ''), 'Sem nome'), created_at, created_at, updated_at, id
      FROM athletes
    SQL

    execute(<<~SQL.squish)
      INSERT INTO person_profiles (person_id, phone, date_of_birth, created_at, updated_at)
      SELECT p.id, a.phone::text, a.date_of_birth, a.created_at, a.updated_at
      FROM athletes a
      JOIN people p ON p.legacy_athlete_id = a.id
      WHERE a.phone IS NOT NULL OR a.date_of_birth IS NOT NULL
    SQL
  end

  def copy_legacy_sessions
    execute(<<~SQL.squish)
      CREATE TEMP TABLE legacy_sessions ON COMMIT DROP AS
      SELECT id AS match_id,
             coalesce(date, created_at::date) AS played_on,
             coalesce(nullif(trim(location), ''), 'COPM') AS location
      FROM matches
    SQL

    execute(<<~SQL.squish)
      INSERT INTO sessions (played_on, location)
      SELECT DISTINCT played_on, location FROM legacy_sessions
      ON CONFLICT (played_on, location) DO NOTHING
    SQL

    execute(<<~SQL.squish)
      INSERT INTO attendances (session_id, person_id, role)
      SELECT DISTINCT s.id, p.id, 'line'
      FROM athlete_matches am
      JOIN people p ON p.legacy_athlete_id = am.athlete_id
      JOIN legacy_sessions l ON l.match_id = am.match_id
      JOIN sessions s ON s.played_on = l.played_on AND s.location = l.location
      ON CONFLICT (session_id, person_id) DO NOTHING
    SQL
  end

  def repoint_payments
    add_column(:payments, :person_id, :uuid)
    add_column(:payments, :session_id, :uuid)

    execute(<<~SQL.squish)
      UPDATE payments SET person_id = p.id
      FROM people p
      WHERE p.legacy_athlete_id = payments.athlete_id
    SQL

    execute(<<~SQL.squish)
      UPDATE payments SET session_id = s.id
      FROM legacy_sessions l
      JOIN sessions s ON s.played_on = l.played_on AND s.location = l.location
      WHERE l.match_id = payments.match_id
    SQL

    remove_column(:payments, :athlete_id)
    remove_column(:payments, :match_id)
    change_column_null(:payments, :person_id, false)
    change_column_null(:payments, :session_id, false)
    add_index(:payments, :person_id)
    add_index(:payments, :session_id)
    add_foreign_key(:payments, :people, column: :person_id)
    add_foreign_key(:payments, :sessions)
  end

  def create_legacy_views
    execute(<<~SQL.squish)
      CREATE VIEW athletes WITH (security_invoker = true) AS
      SELECT p.id, p.name, pp.phone, pp.date_of_birth, p.created_at, p.updated_at
      FROM people p
      LEFT JOIN person_profiles pp ON pp.person_id = p.id
    SQL

    execute(<<~SQL.squish)
      CREATE VIEW matches WITH (security_invoker = true) AS
      SELECT id, played_on AS date, location, created_at, updated_at FROM sessions
    SQL

    execute(<<~SQL.squish)
      CREATE VIEW athlete_matches WITH (security_invoker = true) AS
      SELECT id, person_id AS athlete_id, session_id AS match_id, created_at, updated_at FROM attendances
    SQL
  end
end
