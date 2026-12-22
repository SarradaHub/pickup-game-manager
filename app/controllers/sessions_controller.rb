class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i(new create)
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to(new_session_path, alert: "Muitas tentativas. Tente de novo em alguns minutos.") }

  def new
    redirect_to(root_path) if admin_signed_in?
  end

  def create
    result = SupabaseAuth.sign_in(email: params[:email], password: params[:password])

    if result.success?
      redirect_to(start_admin_session(result.admin))
    else
      flash.now[:alert] = result.error
      render(:new, status: :unprocessable_content)
    end
  end

  def destroy
    reset_session
    redirect_to(new_session_path, notice: "Você saiu.")
  end
end
