module NavigationHelper
  NAV_ITEMS = [
    { label: "Painel", icon: "gauge", path: :root_path, root: "dashboard#index", controllers: %w(dashboard) },
    { label: "Atletas", icon: "users", path: :atletas_path, root: "athletes#index", controllers: %w(athletes) },
    { label: "Financeiro", icon: "wallet", path: :pagamentos_path, root: "payments#index",
      controllers: %w(payments incomes expenses debtors), dropdown: true },
    { label: "Planejamento", short_label: "Planejar", icon: "calculator", path: :planejamento_path,
      root: "financial_plannings#show",
      controllers: %w(financial_plannings financial_settings planned_events planned_event_costs) },
  ].freeze

  FINANCE_ITEMS = [
    { label: "Pagamentos", menu_label: "Pagamentos", path: :pagamentos_path, controller: "payments",
      badge: "Entradas", tone: :positive },
    { label: "Receitas", menu_label: "Receitas extras", path: :receitas_path, controller: "incomes",
      badge: "Entradas", tone: :positive },
    { label: "Despesas", menu_label: "Despesas", path: :despesas_path, controller: "expenses",
      badge: "Saídas", tone: :negative },
    { label: "Devedores", menu_label: "Devedores", path: :devedores_path, controller: "debtors",
      badge: "Pendentes", tone: :warning },
  ].freeze

  BREADCRUMB_SECTIONS = {
    athletes: ["Atletas", :atletas_path],
    matches: ["Jogos", :matches_path],
    payments: ["Pagamentos", :pagamentos_path],
    incomes: ["Receitas", :receitas_path],
    expenses: ["Despesas", :despesas_path],
    planning: ["Planejamento", :planejamento_path],
  }.freeze

  BADGE_TONES = {
    positive: "bg-success-50 text-success-800",
    negative: "bg-error-50 text-error-800",
    warning: "bg-warning-50 text-warning-800",
  }.freeze

  ACTIVE_NAV_CLASSES = "bg-secondary-50 text-secondary-700 font-semibold border-secondary-600".freeze
  IDLE_NAV_CLASSES = "text-gray-700 font-medium border-transparent hover:bg-gray-100 hover:text-gray-900".freeze

  def nav_items = NAV_ITEMS

  def finance_items = FINANCE_ITEMS

  def nav_active?(item)
    item[:controllers].include?(controller_name)
  end

  # "page" only on the section's root page; deeper pages of the section get "true".
  def nav_aria_current(item)
    return unless nav_active?(item)

    current_action == item[:root] ? "page" : "true"
  end

  def finance_aria_current(item)
    return unless controller_name == item[:controller]

    action_name == "index" ? "page" : "true"
  end

  def nav_state_classes(active)
    active ? ACTIVE_NAV_CLASSES : IDLE_NAV_CLASSES
  end

  def badge_tone_classes(tone)
    BADGE_TONES.fetch(tone)
  end

  # breadcrumb(:athletes, [@athlete.name, athlete_path(@athlete)], "Editar")
  def breadcrumb(section, *trail)
    label, path_helper = BREADCRUMB_SECTIONS.fetch(section)
    crumbs = [["Painel", root_path], [label, public_send(path_helper)]]
    crumbs.concat(trail.map { |crumb| Array(crumb) })
    render("shared/breadcrumb", crumbs: crumbs)
  end

  private

  def current_action = "#{controller_name}##{action_name}"
end
