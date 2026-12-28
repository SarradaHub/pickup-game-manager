class FinancialPlanning
  # Jogos, presença média, receita, despesa e resultado de cada um dos últimos meses.
  class MonthlyHistory
    Row = Data.define(:month, :games, :average_attendance, :income, :expenses, :result)

    def self.rows(today: Time.zone.today, months: 6)
      new(today:, months:).rows
    end

    def initialize(today:, months:)
      @today = today
      @months = months
    end

    def rows
      starts.map { |month| row_for(month) }
    end

    private

    attr_reader :today, :months

    def starts
      first = today.beginning_of_month - (months - 1).months
      (0...months).map { |offset| first + offset.months }
    end

    def row_for(month)
      range = month.all_month
      games = Match.where(played_on: range)
      game_count = games.count
      presences = AthleteMatch.where(session_id: games.select(:id)).count
      summary = FinancialSummary.period_summary(range)
      Row.new(
        month: month,
        games: game_count,
        average_attendance: game_count.zero? ? 0 : (presences.to_f / game_count).round(1),
        income: summary[:income_value],
        expenses: summary[:expenses_value],
        result: summary[:profit],
      )
    end
  end
end
