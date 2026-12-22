class PasswordResetsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 5, within: 15.minutes, only: :create,
             with: -> { redirect_to(new_session_password_reset_path, alert: "Muitos pedidos. Tente mais tarde.") }

  def new; end

  def create
    if SupabaseAuth.recover(email: params[:email], redirect_to: session_callback_url)
      redirect_to(new_session_path,
                  notice: "Se houver uma conta com esse e-mail, enviamos um link para criar uma nova senha.")
    else
      flash.now[:alert] = SupabaseAuth::ERRORS[:unavailable]
      render(:new, status: :unprocessable_content)
    end
  end
end
