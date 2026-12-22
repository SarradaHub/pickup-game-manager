class SocialSignInsController < ApplicationController
  allow_unauthenticated_access

  def show
    provider = params[:provider]
    unless SupabaseAuth.enabled_providers.include?(provider)
      return redirect_to(new_session_path, alert: "Esse login não está disponível.")
    end

    redirect_to(SupabaseAuth.authorize_url(provider, redirect_to: session_callback_url), allow_other_host: true)
  end
end
