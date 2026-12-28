class ApplicationController < ActionController::Base
  include Authentication
  include ReturnsToOrigin

  layout :app_layout

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  private

  def app_layout
    turbo_frame_request? ? false : "application"
  end

  # "[Entidade] [ação] com sucesso." for the current controller, from config/locales/pt-BR.yml.
  def success_message(action = action_name, **)
    t("flash.#{controller_path.tr("/", ".")}.#{action}", **)
  end
end
