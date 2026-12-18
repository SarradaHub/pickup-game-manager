module Listable
  extend ActiveSupport::Concern
  include Pagy::Method

  PER_PAGE = 20

  included do
    helper_method :list_filters, :list_sorts, :current_sort
  end

  private

  def search_term
    params[:q].to_s.strip.presence
  end

  def ilike(columns, term)
    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(term)}%"
    [columns.map { |column| "CAST(#{column} AS TEXT) ILIKE :pattern" }.join(" OR "), { pattern: pattern }]
  end

  def filter_value(name)
    value = params[name].to_s
    options = list_filters.find { |filter| filter[:name] == name }&.dig(:options)
    value if options&.any? { |_label, option| option.to_s == value }
  end

  def current_sort
    list_sorts.key?(params[:sort]) ? params[:sort] : list_sorts.keys.first
  end

  def sorted(scope)
    scope.order(list_sorts.fetch(current_sort).fetch(:order))
  end

  def paginate(scope)
    @pagy, records = pagy(:offset, scope, limit: PER_PAGE)
    records
  end

  # Override in the controller: [{ name:, label:, options: [[label, value], ...] }], at most two.
  def list_filters
    []
  end

  # Override in the controller: { "key" => { label:, order: } }; the first key is the default.
  def list_sorts
    {}
  end
end
