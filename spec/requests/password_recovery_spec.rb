require "rails_helper"

RSpec.describe("Recuperação de senha e login social", :signed_out, type: :request) do
  let(:admin) { SupabaseAuth::Admin.new(id: "u1", email: "org@pelada.test") }
  let(:admin_result) { SupabaseAuth::Result.new(admin:, error: nil) }

  def failure(reason) = SupabaseAuth::Result.new(admin: nil, error: SupabaseAuth::ERRORS.fetch(reason))

  describe "Esqueci minha senha" do
    it "pede o link com retorno para o pickup e responde igual exista ou não a conta" do
      allow(SupabaseAuth).to(receive(:recover).and_return(true))

      get new_session_password_reset_path
      expect(response.body).to(include("Enviar link"))

      post session_password_reset_path, params: { email: "org@pelada.test" }

      expect(SupabaseAuth).to(have_received(:recover).with(email: "org@pelada.test",
                                                           redirect_to: "http://www.example.com/entrar/retorno"))
      expect(response).to(redirect_to(new_session_path))
      expect(flash[:notice]).to(include("Se houver uma conta com esse e-mail"))
    end

    it "avisa quando o Supabase não responde" do
      allow(SupabaseAuth).to(receive(:recover).and_return(false))

      post session_password_reset_path, params: { email: "org@pelada.test" }

      expect(response).to(have_http_status(:unprocessable_content))
      expect(response.body).to(include("Não foi possível falar com o serviço de login"))
    end
  end

  describe "retorno do Supabase" do
    it "mostra a página que lê o token do fragmento da URL" do
      get session_callback_path

      expect(response).to(have_http_status(:ok))
      expect(response.body).to(include('data-controller="auth-callback"'))
    end

    it "abre o app para o admin que voltou do login social" do
      allow(SupabaseAuth).to(receive(:admin_from_token).with("tok").and_return(admin_result))

      post session_callback_path, params: { access_token: "tok" }

      expect(response).to(redirect_to(root_path))
      expect(session[:admin_id]).to(eq("u1"))
    end

    it "recusa quem não é admin" do
      allow(SupabaseAuth).to(receive(:admin_from_token).and_return(failure(:not_admin)))

      post session_callback_path, params: { access_token: "tok" }

      expect(response).to(redirect_to(new_session_path))
      expect(flash[:alert]).to(eq("Esta conta não é de administrador."))
      expect(session[:admin_id]).to(be_nil)
    end
  end

  describe "nova senha" do
    before { allow(SupabaseAuth).to(receive(:admin_from_token).with("tok").and_return(admin_result)) }

    def arrive_from_recovery_link
      post(session_callback_path, params: { access_token: "tok", type: "recovery" })
    end

    it "pede a nova senha sem abrir o app e entra depois de salvar" do
      arrive_from_recovery_link
      expect(response).to(redirect_to(edit_session_password_path))
      expect(session[:admin_id]).to(be_nil)

      get edit_session_password_path
      expect(response.body).to(include("Salvar nova senha"))

      allow(SupabaseAuth).to(receive(:update_password).with(access_token: "tok", password: "senha-nova-123")
                                                      .and_return(admin_result))
      patch session_password_path, params: { password: "senha-nova-123" }

      expect(response).to(redirect_to(root_path))
      expect(flash[:notice]).to(eq("Senha alterada."))
      expect(session[:admin_id]).to(eq("u1"))
      expect(session[:recovery_token]).to(be_nil)
    end

    it "mantém o formulário quando o Supabase recusa a senha" do
      arrive_from_recovery_link
      allow(SupabaseAuth).to(receive(:update_password).and_return(failure(:rejected_password)))

      patch session_password_path, params: { password: "curta" }

      expect(response).to(have_http_status(:unprocessable_content))
      expect(response.body).to(include("A senha não foi aceita"))
    end

    it "manda para o login quem chega sem o link" do
      get edit_session_password_path

      expect(response).to(redirect_to(new_session_path))
      expect(flash[:alert]).to(include("O link expirou"))
    end
  end

  describe "login social" do
    it "mostra só os provedores ligados no Supabase" do
      allow(SupabaseAuth).to(receive(:enabled_providers).and_return(["github"]))

      get new_session_path

      expect(response.body).to(include("GitHub"))
      expect(response.body).not_to(include("Facebook"))
      expect(response.body).to(include("Esqueci minha senha"))
    end

    it "manda para o Supabase com retorno para o pickup" do
      allow(SupabaseAuth).to(receive(:enabled_providers).and_return(["google"]))
      allow(SupabaseAuth).to(receive(:authorize_url).with("google", redirect_to: "http://www.example.com/entrar/retorno")
                                                    .and_return("https://projeto.supabase.co/auth/v1/authorize?provider=google"))

      get session_social_sign_in_path("google")

      expect(response).to(redirect_to("https://projeto.supabase.co/auth/v1/authorize?provider=google"))
    end

    it "recusa provedor desligado" do
      get session_social_sign_in_path("facebook")

      expect(response).to(redirect_to(new_session_path))
      expect(flash[:alert]).to(eq("Esse login não está disponível."))
    end
  end
end
