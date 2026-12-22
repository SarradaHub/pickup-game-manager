module AdminSession
  ADMIN = SupabaseAuth::Admin.new(id: "00000000-0000-0000-0000-00000000a0a0", email: "admin@pelada.test")

  def sign_in_as_admin
    allow(SupabaseAuth).to(receive(:sign_in).and_return(SupabaseAuth::Result.new(admin: ADMIN, error: nil)))
    post(session_path, params: { email: ADMIN.email, password: "senha" })
  end

  def sign_in_controller_as_admin
    session[:admin_id] = ADMIN.id
    session[:admin_email] = ADMIN.email
    session[:admin_signed_in_at] = Time.current.to_i
  end
end

RSpec.configure do |config|
  config.include(AdminSession, type: :request)
  config.include(AdminSession, type: :controller)

  config.before(type: :request) { allow(SupabaseAuth).to(receive(:enabled_providers).and_return([])) }

  # Todas as telas exigem admin; marque o exemplo com :signed_out para testar sem login.
  config.before(type: :request) { |example| sign_in_as_admin unless example.metadata[:signed_out] }
  config.before(type: :controller) { |example| sign_in_controller_as_admin unless example.metadata[:signed_out] }
end
