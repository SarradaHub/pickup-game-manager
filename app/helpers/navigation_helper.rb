module NavigationHelper
  NAV_ITEMS = [
    { label: "Painel", icon: "gauge", path: :root_path, root: "dashboard#index", controllers: %w(dashboard) },
    { label: "Jogos", icon: "calendar-days", path: :jogos_path, root: "matches#index", controllers: %w(matches) },
    { label: "Atletas", icon: "users", path: :atletas_path, root: "athletes#index", controllers: %w(athletes) },
    { label: "Financeiro", icon: "wallet", path: :pagamentos_path, root: "payments#index",
      controllers: %w(payments incomes expenses debtors), dropdown: true },
    { label: "Planejamento", short_label: "Planejar", icon: "arrow-trend-up", path: :planejamento_path,
      root: "financial_plannings#show",
      controllers: %w(financial_plannings financial_settings planned_events planned_event_costs friendly_incomes) },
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
    matches: ["Jogos", :jogos_path],
    payments: ["Pagamentos", :pagamentos_path],
    incomes: ["Receitas", :receitas_path],
    expenses: ["Despesas", :despesas_path],
    debtors: ["Devedores", :devedores_path],
    planning: ["Planejamento", :planejamento_path],
  }.freeze

  FINANCE_CONTROLLERS = %w(payments incomes expenses debtors).freeze

  BADGE_TONES = {
    positive: "bg-success-50 text-success-800",
    negative: "bg-error-50 text-error-800",
    warning: "bg-warning-50 text-warning-800",
  }.freeze

  ACTIVE_NAV_CLASSES = "bg-secondary-100 text-secondary-800 font-semibold".freeze
  IDLE_NAV_CLASSES = "text-gray-600 font-medium hover:bg-gray-100 hover:text-gray-900".freeze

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

  def finance_tab_count(item)
    case item[:controller]
    when "payments" then Payment.count
    when "incomes" then Income.count
    when "expenses" then Expense.count
    else Payment.pending.distinct.count(:person_id)
    end
  end

  # breadcrumb(:athletes, [@athlete.name, athlete_path(@athlete)], "Editar")
  # Finance pages use Painel / Financeiro / Aba; every other page except the dashboard
  # starts with Painel / Seção.
  def breadcrumb(section, *trail)
    crumbs = finance_section?(section) ? finance_crumbs(section) : section_crumbs(section)
    crumbs.concat(trail.map { |crumb| Array(crumb) })
    render("shared/breadcrumb", crumbs: crumbs)
  end

  # Index pages that used to omit the trail.
  def index_breadcrumb
    return if controller_name == "dashboard"

    section = controller_name == "financial_plannings" ? :planning : controller_name.to_sym
    breadcrumb(section) if BREADCRUMB_SECTIONS.key?(section)
  end

  private

  def current_action = "#{controller_name}##{action_name}"

  def finance_section?(section)
    %i(payments incomes expenses debtors).include?(section)
  end

  def section_crumbs(section)
    label, path_helper = BREADCRUMB_SECTIONS.fetch(section)
    [["Painel", root_path], [label, public_send(path_helper)]]
  end

  def finance_crumbs(section)
    label, path_helper = BREADCRUMB_SECTIONS.fetch(section)
    label = "Receitas extras" if section == :incomes
    [["Painel", root_path], ["Financeiro", pagamentos_path], [label, public_send(path_helper)]]
  end
end
