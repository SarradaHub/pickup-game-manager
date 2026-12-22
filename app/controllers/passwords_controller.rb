class PasswordsController < ApplicationController
  allow_unauthenticated_access
  before_action :require_recovery_token
  rate_limit to: 10, within: 3.minutes, only: :update,
             with: -> { redirect_to(new_session_path, alert: "Muitas tentativas. Tente de novo em alguns minutos.") }

  def edit; end

  def update
    result = SupabaseAuth.update_password(access_token: session[:recovery_token], password: params[:password])

    if result.success?
      redirect_to(start_admin_session(result.admin), notice: "Senha alterada.")
    elsif result.error == SupabaseAuth::ERRORS[:rejected_password]
      flash.now[:alert] = result.error
      render(:edit, status: :unprocessable_content)
    else
      reset_session
      redirect_to(new_session_path, alert: result.error)
    end
  end

  private

  def require_recovery_token
    return if session[:recovery_token].present?

    redirect_to(new_session_path, alert: SupabaseAuth::ERRORS[:invalid_link])
  end
end
