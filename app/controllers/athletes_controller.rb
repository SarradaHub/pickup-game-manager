class AthletesController < ApplicationController
  include Listable
  include SyncsDailyCharges

  before_action :set_athlete, only: %i(show edit update destroy)

  SORTS = {
    "nome" => { label: "Nome (A–Z)", order: { name: :asc } },
    "recentes" => { label: "Cadastro mais recente", order: { created_at: :desc } },
  }.freeze
  SITUATIONS = [["Com pendência", "pendente"], ["Em dia", "em_dia"]].freeze

  def index
    scope = Athlete.preload(:person_profile)
    if search_term
      scope = scope.left_joins(:person_profile).where(*ilike(%w(people.name person_profiles.phone), search_term))
    end
    pending_ids = Payment.pending.select(:person_id)
    scope = case filter_value(:situacao)
            when "pendente" then scope.where(id: pending_ids)
            when "em_dia" then scope.where.not(id: pending_ids)
            else scope
            end
    @athletes = paginate(sorted(scope))
    @pending_athlete_ids = Payment.pending.where(person_id: @athletes.map(&:id)).distinct.pluck(:person_id).to_set
  end

  def show; end

  def new
    @athlete = Athlete.new
  end

  def edit; end

  def create
    @athlete = Athlete.new(athlete_params)

    respond_to do |format|
      if @athlete.save
        format.html { redirect_to(@athlete, notice: success_message(:create)) }
        format.json { render(:show, status: :created, location: @athlete) }
      else
        format.html { render(:new, status: :unprocessable_content) }
        format.json { render(json: @athlete.errors, status: :unprocessable_content) }
      end
    end
  end

  def update
    respond_to do |format|
      if @athlete.update(athlete_params)
        format.html { redirect_to(@athlete, notice: success_message(:update), status: :see_other) }
        format.json { render(:show, status: :ok, location: @athlete) }
      else
        format.html { render(:edit, status: :unprocessable_content) }
        format.json { render(json: @athlete.errors, status: :unprocessable_content) }
      end
    end
  end

  def destroy
    @athlete.destroy!

    respond_to do |format|
      format.html { redirect_to(athletes_path, notice: success_message(:destroy), status: :see_other) }
      format.json { head(:no_content) }
    end
  end

  private

  def list_filters = [{ name: :situacao, label: "Situação", options: SITUATIONS }]

  def list_sorts = SORTS

  def set_athlete
    @athlete = Athlete.find(params.expect(:id))
  end

  def athlete_params
    params.expect(athlete: %i(name phone date_of_birth))
  end
end
