require "rails_helper"

RSpec.describe(FinancialPlanningsController, type: :controller) do
  render_views

  describe "GET #show" do
    it "mostra os números padrão da planilha" do
      get :show

      expect(response).to(be_successful)
      expect(response.body).to(include("R$ 930,00"))
      expect(response.body).to(include("R$ 840,00"))
      expect(response.body).to(include("R$ 5.040,00"))
      expect(response.body).to(include("R$ 46,00"))
      expect(response.body).to(include("-R$ 5.080,00"))
      expect(response.body).to(include("Déficit"))
      expect(response.body).to(include("Amostra histórica indisponível"))
    end
  end
end
