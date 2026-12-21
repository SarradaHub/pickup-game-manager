# O banco é compartilhado com o Supabase do patron-team, que expõe o schema public
# pela API. RLS sem policies fecha essas tabelas para anon e authenticated; o Rails
# conecta como dono das tabelas e não é afetado.
class EnableRowLevelSecurity < ActiveRecord::Migration[8.1]
  TABLES = %w(
    people
    person_profiles
    goalkeepers
    sessions
    attendances
    payments
    expenses
    incomes
    financial_settings
    transaction_categories
    planned_events
    planned_event_costs
    schema_migrations
    ar_internal_metadata
  ).freeze

  def up
    TABLES.each { |table| execute("ALTER TABLE #{table} ENABLE ROW LEVEL SECURITY") }
  end

  def down
    TABLES.each { |table| execute("ALTER TABLE #{table} DISABLE ROW LEVEL SECURITY") }
  end
end
