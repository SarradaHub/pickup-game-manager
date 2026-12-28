# Lê config/catalog.yml. Listas, rótulos e limites ficam nesse arquivo.
class Catalog
  PATH = Rails.root.join("config/catalog.yml")
  COST_QUANTITIES = %w(people goalkeepers matches_per_event).freeze
  COST_AMOUNTS = %w(prize_tier cost_per_match bbq_per_person goalkeeper_extra).freeze

  class << self
    def keys(section)
      entries(section).keys
    end

    def labels(section)
      entries(section).transform_values { |entry| entry.fetch("label") }
    end

    def label(section, key, field: "label")
      entries(section).dig(key.to_s, field).presence || key.to_s
    end

    def options(section, field: "label")
      entries(section).map { |key, entry| [entry.fetch(field), key] }
    end

    def tone(section, key)
      entries(section).dig(key.to_s, "tone")&.to_sym || :neutral
    end

    def limit(name)
      data.fetch("limits").fetch(name.to_s)
    end

    def bound(name)
      low, high = data.fetch("bounds").fetch(name.to_s)
      low..high
    end

    def default_match_formats
      Array(data.fetch("default_match_formats")).join("\n")
    end

    def default_prize_tier
      data.fetch("default_prize_tier")
    end

    def default_match_status
      data.fetch("default_match_status")
    end

    def default_manual_payment_status
      data.fetch("default_manual_payment_status")
    end

    def prize_setting_field(tier)
      entries("prize_tiers").fetch(tier.to_s).fetch("setting_field")
    end

    def scenario_pick(key)
      entries("projection_scenarios").fetch(key.to_s).fetch("pick")
    end

    def requires_description?(kind)
      entries("event_cost_kinds").dig(kind.to_s, "requires_description") == true
    end

    def category_names
      data.fetch("category_names").transform_keys(&:to_sym)
    end

    def default_event_costs
      data.fetch("default_event_costs").map(&:symbolize_keys)
    end

    def default_event_cost_labels
      default_event_costs.map { |line| label(:event_cost_kinds, line.fetch(:kind)) }
    end

    def data
      mtime = PATH.mtime
      return @data if @data && @mtime == mtime

      loaded = YAML.safe_load_file(PATH)
      validate!(loaded)
      @mtime = mtime
      @data = loaded
    end

    private

    def entries(section)
      data.fetch(section.to_s)
    end

    def validate!(loaded)
      raise(ArgumentError, "catalog.yml precisa ser um mapa") unless loaded.is_a?(Hash)

      loaded.fetch("default_event_costs").each do |line|
        quantity = line.fetch("quantity")
        amount = line.fetch("amount")
        quantity_ok = quantity.is_a?(Integer) || COST_QUANTITIES.include?(quantity.to_s)
        amount_ok = COST_AMOUNTS.include?(amount.to_s)
        raise(ArgumentError, "despesa padrão inválida: #{line.inspect}") unless quantity_ok && amount_ok
      end
    end
  end
end
