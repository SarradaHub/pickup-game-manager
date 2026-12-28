class MatchesController < ApplicationController
  include Listable

  before_action :set_match, only: %i(show edit update destroy attendance)

  SORTS = {
    "proxima" => { label: "Data mais próxima", order: { played_on: :asc, id: :asc } },
    "recente" => { label: "Data mais recente", order: { played_on: :desc, id: :desc } },
  }.freeze

  def index
    scope = Match.all
    scope = scope.where(*ilike(%w(sessions.title sessions.location), search_term)) if search_term
    scope = scope.where(status: filter_value(:status)) if filter_value(:status)
    @matches = paginate(sorted(scope).preload(:athlete_matches))
    @setting = FinancialSetting.current
    @scheduled_count = Match.scheduled.count
    @season_count = Match.count
    @selected_match = selected_match
    @roster_athletes = Athlete.order(:name)
    @confirmed_ids = @selected_match ? @selected_match.athlete_matches.to_set(&:person_id) : Set.new
  end

  def show; end

  def new
    @match = Match.new(date: Time.zone.today, status: "scheduled")
  end

  def edit; end

  def create
    @match = Match.new(match_params)

    respond_to do |format|
      if @match.save
        format.html { redirect_after_save(@match, notice: success_message(:create)) }
        format.json { render(:show, status: :created, location: @match) }
      else
        format.html { render(:new, status: :unprocessable_content) }
        format.json { render(json: @match.errors, status: :unprocessable_content) }
      end
    end
  end

  def update
    respond_to do |format|
      if @match.update(match_params)
        format.html { redirect_after_save(@match, notice: success_message(:update), status: :see_other) }
        format.json { render(:show, status: :ok, location: @match) }
      else
        format.html { render(:edit, status: :unprocessable_content) }
        format.json { render(json: @match.errors, status: :unprocessable_content) }
      end
    end
  end

  def destroy
    @match.destroy!

    respond_to do |format|
      format.html { redirect_to(matches_path, notice: success_message(:destroy), status: :see_other) }
      format.json { head(:no_content) }
    end
  end

  # Confirma ou remove o atleta da lista. Não cria pagamento.
  def attendance
    athlete = Athlete.find(params.expect(:athlete_id))
    record = @match.athlete_matches.find_by(person_id: athlete.id)
    if record
      record.destroy!
    else
      role = athlete.goalkeeper&.goalkeeper_only? ? "goalkeeper" : "line"
      @match.athlete_matches.create!(athlete: athlete, role: role)
    end

    redirect_to(jogos_path(request.query_parameters.merge(jogo: @match.id)), status: :see_other)
  end

  private

  def list_filters
    [{ name: :status, label: "Status", options: Match.status_options }]
  end

  def list_sorts = SORTS

  def selected_match
    chosen = Match.preload(:athlete_matches).find_by(id: params[:jogo]) if params[:jogo].present?
    chosen || @matches.first
  end

  def set_match
    @match = Match.find(params.expect(:id))
  end

  def match_params
    params.expect(match: %i(date location title starts_at capacity court_cost status format))
  end
end
