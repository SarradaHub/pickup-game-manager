require "rails_helper"

RSpec.describe("Login de admin", :signed_out, type: :request) do
  include ActiveSupport::Testing::TimeHelpers

  let(:admin) { SupabaseAuth::Admin.new(id: "u1", email: "org@pelada.test") }

  def stub_sign_in(admin: nil, error: nil)
    allow(SupabaseAuth).to(receive(:sign_in).and_return(SupabaseAuth::Result.new(admin:, error:)))
  end

  it "manda para o login quem não entrou e volta para a página pedida depois" do
    get athletes_path
    expect(response).to(redirect_to(new_session_path))

    stub_sign_in(admin:)
    post session_path, params: { email: admin.email, password: "senha" }

    expect(response).to(redirect_to(athletes_path))
    follow_redirect!
    expect(response).to(have_http_status(:ok))
  end

  it "mostra o erro e não abre o app quando o login é recusado" do
    stub_sign_in(error: "Esta conta não é de administrador.")

    post session_path, params: { email: "fora@pelada.test", password: "senha" }

    expect(response).to(have_http_status(:unprocessable_content))
    expect(response.body).to(include("Esta conta não é de administrador."))
    get root_path
    expect(response).to(redirect_to(new_session_path))
  end

  it "encerra a sessão ao sair" do
    stub_sign_in(admin:)
    post session_path, params: { email: admin.email, password: "senha" }

    delete session_path

    expect(response).to(redirect_to(new_session_path))
    get root_path
    expect(response).to(redirect_to(new_session_path))
  end

  it "expira a sessão depois de 7 dias" do
    stub_sign_in(admin:)
    post session_path, params: { email: admin.email, password: "senha" }

    travel(Authentication::SESSION_TTL + 1.minute) do
      get root_path
      expect(response).to(redirect_to(new_session_path))
    end
  end

  it "deixa health checks e a API (com token próprio) fora do login" do
    get rails_health_check_path
    expect(response).to(have_http_status(:ok))

    get health_path
    expect(response).to(have_http_status(:ok))

    get api_v1_athletes_path
    expect(response).to(have_http_status(:unauthorized))
  end
end
