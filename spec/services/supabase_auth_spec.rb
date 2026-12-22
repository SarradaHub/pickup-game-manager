require "rails_helper"

RSpec.describe(SupabaseAuth) do
  let(:stubs) { Faraday::Adapter::Test::Stubs.new }
  let(:auth) { described_class.new(url: "https://projeto.supabase.co", key: "sb_publishable_x", adapter: [:test, stubs]) }

  def stub_token(status, body)
    stubs.post("/auth/v1/token?grant_type=password") do |env|
      expect(env.request_headers["apikey"]).to(eq("sb_publishable_x"))
      expect(JSON.parse(env.body)).to(eq("email" => "org@pelada.test", "password" => "senha"))
      [status, { "Content-Type" => "application/json" }, body.to_json]
    end
  end

  it "entra com a conta de papel admin" do
    stub_token(200, user: { id: "u1", email: "org@pelada.test", app_metadata: { role: "admin" } })

    result = auth.sign_in(email: " org@pelada.test ", password: "senha")

    expect(result).to(be_success)
    expect(result.admin).to(eq(SupabaseAuth::Admin.new(id: "u1", email: "org@pelada.test")))
  end

  it "recusa conta sem papel admin, mesmo com role em user_metadata" do
    stub_token(200, user: { id: "u2", email: "org@pelada.test", app_metadata: {}, user_metadata: { role: "admin" } })

    result = auth.sign_in(email: "org@pelada.test", password: "senha")

    expect(result).not_to(be_success)
    expect(result.error).to(eq("Esta conta não é de administrador."))
  end

  it "traduz senha errada" do
    stub_token(400, error: "invalid_grant", error_description: "Invalid login credentials")

    expect(auth.sign_in(email: "org@pelada.test", password: "senha").error).to(eq("E-mail ou senha inválidos."))
  end

  it "avisa quando o Supabase falha" do
    stub_token(500, error: "boom")

    expect(auth.sign_in(email: "org@pelada.test", password: "senha").error)
      .to(eq("Não foi possível falar com o serviço de login. Tente de novo."))
  end

  it "não chama o Supabase sem configuração ou sem senha" do
    unconfigured = described_class.new(url: nil, key: nil, adapter: [:test, stubs])

    expect(unconfigured.sign_in(email: "org@pelada.test", password: "senha")).not_to(be_success)
    expect(auth.sign_in(email: "org@pelada.test", password: "").error).to(eq("E-mail ou senha inválidos."))
  end
end
