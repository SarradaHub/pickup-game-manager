# O Supabase devolve o token no fragmento da URL (#access_token=...), que o servidor não recebe.
# O show lê o fragmento no navegador e o envia por POST para o create.
class SessionCallbacksController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to(new_session_path, alert: "Muitas tentativas. Tente de novo em alguns minutos.") }

  def show; end

  def create
    result = SupabaseAuth.admin_from_token(params[:access_token])
    return redirect_to(new_session_path, alert: result.error) unless result.success?

    if params[:type] == "recovery"
      reset_session
      session[:recovery_token] = params[:access_token]
      redirect_to(edit_session_password_path)
    else
      redirect_to(start_admin_session(result.admin))
    end
  end
end
