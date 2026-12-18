module Patron
  class AttendanceSample
    def self.fetch
      return nil unless ApplicationRecord.connected?

      ApplicationRecord.connect
      peladas, presences, counts = snapshot
      summarize(peladas, presences, counts)
    rescue ActiveRecord::ActiveRecordError, PG::Error
      nil
    ensure
      ApplicationRecord.disconnect if ApplicationRecord.connected?
    end

    def self.snapshot
      [Pelada.count, PeladaPlayer.count, PeladaPlayer.group(:player_id).count.values]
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
