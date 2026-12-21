module Patron
  class AttendanceSample
    def self.fetch
      return nil unless ApplicationRecord.connected?

      summarize(*snapshot)
    rescue ActiveRecord::ActiveRecordError, PG::Error
      nil
    end

    def self.snapshot
      presences = PeladaPlayer.joins(:pelada).merge(Pelada.played)
      [presences.distinct.count(:session_id), presences.count, presences.group(:person_id).count.values]
    end

    def self.summarize(peladas, presences, counts)
      {
        unique_players: counts.size,
        peladas: peladas,
        presences: presences,
        average: peladas.zero? ? 0 : (presences.to_f / peladas).round(2),
        with_one: counts.count { |total| total == 1 },
        with_at_least_two: counts.count { |total| total >= 2 },
        with_at_least_three: counts.count { |total| total >= 3 },
        with_at_least_four: counts.count { |total| total >= 4 },
      }
    end
  end
end
