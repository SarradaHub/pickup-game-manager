module Authentication
  extend ActiveSupport::Concern

  def self.session_ttl
    Catalog.limit(:session_days).days
  end

  included do
    before_action :require_admin
    helper_method :admin_signed_in?, :current_admin_email
  end

  class_methods do
    def allow_unauthenticated_access(**)
      skip_before_action(:require_admin, **)
    end
  end

  private

  def admin_signed_in?
    session[:admin_id].present? && session[:admin_signed_in_at].to_i > Authentication.session_ttl.ago.to_i
  end

  def current_admin_email
    session[:admin_email] if admin_signed_in?
  end

  def require_admin
    return if admin_signed_in?

    session[:return_to_after_sign_in] = request.fullpath if request.get? || request.head?
    redirect_to(new_session_path)
  end

  def start_admin_session(admin)
    return_to = session[:return_to_after_sign_in]
    reset_session
    session[:admin_id] = admin.id
    session[:admin_email] = admin.email
    session[:admin_signed_in_at] = Time.current.to_i
    return_to || root_path
  end
end
