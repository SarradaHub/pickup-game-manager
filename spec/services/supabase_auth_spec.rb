require "rails_helper"

RSpec.describe(SupabaseAuth) do
  let(:stubs) { Faraday::Adapter::Test::Stubs.new }
  let(:auth) { described_class.new(url: "https://projeto.supabase.co", key: "sb_publishable_x", adapter: [:test, stubs]) }
  let(:admin_user) { { id: "u1", email: "org@pelada.test", app_metadata: { role: "admin" } } }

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

  def json(status, body) = [status, { "Content-Type" => "application/json" }, body.to_json]

  it "pede o link de nova senha com o endereço de retorno" do
    stubs.post("/auth/v1/recover?redirect_to=https%3A%2F%2Fpickup.test%2Fentrar%2Fretorno") do |env|
      expect(JSON.parse(env.body)).to(eq("email" => "org@pelada.test"))
      json(200, {})
    end

    expect(auth.recover(email: " org@pelada.test ", redirect_to: "https://pickup.test/entrar/retorno")).to(be(true))
    stubs.verify_stubbed_calls
  end

  it "lê o admin a partir do token devolvido pelo Supabase" do
    stubs.get("/auth/v1/user") do |env|
      expect(env.request_headers["Authorization"]).to(eq("Bearer tok"))
      json(200, admin_user)
    end

    expect(auth.admin_from_token("tok").admin).to(eq(SupabaseAuth::Admin.new(id: "u1", email: "org@pelada.test")))
  end

  it "trata token vencido como link inválido" do
    stubs.get("/auth/v1/user") { json(401, msg: "invalid JWT") }

    expect(auth.admin_from_token("tok").error).to(eq("O link expirou ou já foi usado. Peça um novo."))
  end

  it "troca a senha com o token de recuperação" do
    stubs.put("/auth/v1/user") do |env|
      expect(env.request_headers["Authorization"]).to(eq("Bearer tok"))
      expect(JSON.parse(env.body)).to(eq("password" => "senha-nova-123"))
      json(200, admin_user)
    end

    expect(auth.update_password(access_token: "tok", password: "senha-nova-123")).to(be_success)
  end

  it "recusa senha curta sem chamar o Supabase e traduz a recusa dele" do
    expect(auth.update_password(access_token: "tok", password: "curta").error).to(include("A senha não foi aceita"))

    stubs.put("/auth/v1/user") { json(422, error_code: "same_password") }
    expect(auth.update_password(access_token: "tok",
                                password: "senha-antiga").error).to(include("A senha não foi aceita"))
  end

  it "lista só os provedores sociais ligados" do
    stubs.get("/auth/v1/settings") { json(200, external: { email: true, google: true, github: false, facebook: true }) }

    expect(auth.enabled_providers).to(eq(%w(google facebook)))
  end

  it "monta a URL de login social e recusa provedor desconhecido" do
    url = auth.authorize_url("github", redirect_to: "https://pickup.test/entrar/retorno")

    expect(url).to(eq("https://projeto.supabase.co/auth/v1/authorize?provider=github&redirect_to=https%3A%2F%2Fpickup.test%2Fentrar%2Fretorno"))
    expect { auth.authorize_url("twitter", redirect_to: "x") }.to(raise_error(ArgumentError))
  end
end
