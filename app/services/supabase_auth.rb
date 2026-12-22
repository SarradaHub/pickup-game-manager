require "faraday"

# Confere e-mail e senha no Supabase Auth, a mesma conta de admin usada no patron-team.
# Admin é quem tem app_metadata.role = "admin"; app_metadata só muda com a service role.
class SupabaseAuth
  Admin = Data.define(:id, :email)
  Result = Data.define(:admin, :error) do
    def success? = admin.present?
  end

  ERRORS = {
    invalid_credentials: "E-mail ou senha inválidos.",
    not_admin: "Esta conta não é de administrador.",
    unavailable: "Não foi possível falar com o serviço de login. Tente de novo.",
  }.freeze

  def self.sign_in(email:, password:) = new.sign_in(email:, password:)

  def initialize(url: ENV.fetch("SUPABASE_URL", nil), key: ENV.fetch("SUPABASE_PUBLISHABLE_KEY", nil),
                 adapter: [Faraday.default_adapter])
    @url = url
    @key = key
    @adapter = adapter
  end

  def sign_in(email:, password:)
    return failure(:unavailable) if @url.blank? || @key.blank?
    return failure(:invalid_credentials) if email.blank? || password.blank?

    response = connection.post("/auth/v1/token", { email: email.strip, password: }.to_json) do |request|
      request.params["grant_type"] = "password"
    end
    result_for(response)
  rescue Faraday::Error, JSON::ParserError => e
    Rails.logger.error("SupabaseAuth sign_in: #{e.class}: #{e.message}")
    failure(:unavailable)
  end

  private

  def result_for(response)
    return failure(response.status.in?([400, 401, 422]) ? :invalid_credentials : :unavailable) unless response.success?

    user = JSON.parse(response.body).fetch("user", {})
    return failure(:not_admin) unless user.dig("app_metadata", "role") == "admin"

    Result.new(admin: Admin.new(id: user.fetch("id"), email: user["email"]), error: nil)
  end

  def failure(reason) = Result.new(admin: nil, error: ERRORS.fetch(reason))

  def connection
    Faraday.new(
      url: @url,
      headers: { "apikey" => @key, "Content-Type" => "application/json" },
      request: { open_timeout: 5, timeout: 10 },
    ) { |faraday| faraday.adapter(*@adapter) }
  end
end
