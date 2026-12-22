require "faraday"

# Confere e-mail e senha no Supabase Auth, a mesma conta de admin usada no patron-team.
# Admin é quem tem app_metadata.role = "admin"; app_metadata só muda com a service role.
class SupabaseAuth
  Admin = Data.define(:id, :email)
  Result = Data.define(:admin, :error) do
    def success? = admin.present?
  end

  PROVIDERS = { "google" => "Google", "github" => "GitHub", "facebook" => "Facebook" }.freeze

  ERRORS = {
    invalid_credentials: "E-mail ou senha inválidos.",
    invalid_link: "O link expirou ou já foi usado. Peça um novo.",
    rejected_password: "A senha não foi aceita. Use pelo menos 8 caracteres e uma senha diferente da anterior.",
    not_admin: "Esta conta não é de administrador.",
    unavailable: "Não foi possível falar com o serviço de login. Tente de novo.",
  }.freeze

  class << self
    delegate :sign_in, :recover, :admin_from_token, :update_password, :authorize_url, to: :new

    def enabled_providers
      Rails.cache.fetch("supabase_auth/enabled_providers", expires_in: 10.minutes) { new.enabled_providers }
    end
  end

  def initialize(url: ENV.fetch("SUPABASE_URL", nil), key: ENV.fetch("SUPABASE_PUBLISHABLE_KEY", nil),
                 adapter: [Faraday.default_adapter])
    @url = url
    @key = key
    @adapter = adapter
  end

  def configured? = @url.present? && @key.present?

  def sign_in(email:, password:)
    return failure(:unavailable) unless configured?
    return failure(:invalid_credentials) if email.blank? || password.blank?

    response = connection.post("/auth/v1/token", { email: email.strip, password: }.to_json) do |request|
      request.params["grant_type"] = "password"
    end
    return failure(response.status.in?([400, 401, 422]) ? :invalid_credentials : :unavailable) unless response.success?

    admin_result(JSON.parse(response.body).fetch("user", {}))
  rescue Faraday::Error, JSON::ParserError => e
    unavailable("sign_in", e)
  end

  # O Supabase responde igual para e-mail existente ou não; só falha se o serviço cair.
  def recover(email:, redirect_to:)
    return false unless configured? && email.present?

    response = connection.post("/auth/v1/recover", { email: email.strip }.to_json) do |request|
      request.params["redirect_to"] = redirect_to
    end
    response.success? || response.status == 429
  rescue Faraday::Error => e
    unavailable("recover", e)
    false
  end

  def admin_from_token(access_token)
    return failure(:unavailable) unless configured?
    return failure(:invalid_link) if access_token.blank?

    response = connection.get("/auth/v1/user") { |request| authorize(request, access_token) }
    return failure(response.status.in?([401, 403]) ? :invalid_link : :unavailable) unless response.success?

    admin_result(JSON.parse(response.body))
  rescue Faraday::Error, JSON::ParserError => e
    unavailable("admin_from_token", e)
  end

  def update_password(access_token:, password:)
    return failure(:unavailable) unless configured?
    return failure(:invalid_link) if access_token.blank?
    return failure(:rejected_password) if password.to_s.length < 8

    response = connection.put("/auth/v1/user", { password: }.to_json) { |request| authorize(request, access_token) }
    return failure(update_failure_reason(response.status)) unless response.success?

    admin_result(JSON.parse(response.body))
  rescue Faraday::Error, JSON::ParserError => e
    unavailable("update_password", e)
  end

  def enabled_providers
    return [] unless configured?

    response = connection.get("/auth/v1/settings")
    return [] unless response.success?

    external = JSON.parse(response.body).fetch("external", {})
    PROVIDERS.keys.select { |provider| external[provider] == true }
  rescue Faraday::Error, JSON::ParserError => e
    unavailable("enabled_providers", e)
    []
  end

  def authorize_url(provider, redirect_to:)
    raise(ArgumentError, "provedor desconhecido: #{provider}") unless PROVIDERS.key?(provider)

    "#{@url}/auth/v1/authorize?#{{ provider:, redirect_to: }.to_query}"
  end

  private

  def admin_result(user)
    return failure(:not_admin) unless user.dig("app_metadata", "role") == "admin"

    Result.new(admin: Admin.new(id: user.fetch("id"), email: user["email"]), error: nil)
  end

  def update_failure_reason(status)
    case status
    when 401, 403 then :invalid_link
    when 400, 422 then :rejected_password
    else :unavailable
    end
  end

  def authorize(request, access_token)
    request.headers["Authorization"] = "Bearer #{access_token}"
  end

  def failure(reason) = Result.new(admin: nil, error: ERRORS.fetch(reason))

  def unavailable(operation, error)
    Rails.logger.error("SupabaseAuth #{operation}: #{error.class}: #{error.message}")
    failure(:unavailable)
  end

  def connection
    Faraday.new(
      url: @url,
      headers: { "apikey" => @key, "Content-Type" => "application/json" },
      request: { open_timeout: 5, timeout: 10 },
    ) { |faraday| faraday.adapter(*@adapter) }
  end
end
