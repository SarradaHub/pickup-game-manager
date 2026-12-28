module MatchesHelper
  def match_status_badge(match)
    text_badge(match.status_label, tone: Catalog.tone(:match_statuses, match.status))
  end

  def match_schedule_label(match)
    parts = [l(match.date, format: "%d/%m/%Y")]
    parts << match.starts_at.strftime("%H:%M") if match.starts_at
    parts.join(" ")
  end

  def match_presence_label(match)
    capacity = match.capacity
    capacity ? "#{match.confirmed_count}/#{capacity}" : match.confirmed_count.to_s
  end
end
