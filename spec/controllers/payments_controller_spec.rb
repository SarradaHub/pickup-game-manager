require "rails_helper"

RSpec.describe(PaymentsController, type: :controller) do
  fixtures :transaction_categories, :athletes, :person_profiles, :matches, :payments

  # Enable view rendering for JSON responses
  render_views

  let(:valid_attributes) do
    {
      date: Time.zone.today,
      status: "pending",
      person_id: athletes(:john_doe).id,
      session_id: matches(:weekend_game).id,
      transaction_category_id: transaction_categories(:daily_transaction).id,
      description: "Test payment",
      amount: 15.0,
    }
  end

  let(:invalid_attributes) do
    {
      date: nil,
      status: "",
      person_id: nil,
      session_id: nil,
      description: "",
      amount: nil,
    }
  end

  let(:valid_session) { {} }

  describe "GET #index" do
    it "returns a success response" do
      get :index, params: {}, session: valid_session
      expect(response).to(be_successful)
    end
  end

  describe "GET #show" do
    it "returns a success response" do
      payment = payments(:weekend_payment)
      get :show, params: { id: payment.to_param }, session: valid_session
      expect(response).to(be_successful)
    end
  end

  describe "GET #new" do
    it "returns a success response" do
      get :new, params: {}, session: valid_session
      expect(response).to(be_successful)
    end
  end

  describe "GET #edit" do
    it "returns a success response" do
      payment = payments(:weekend_payment)
      get :edit, params: { id: payment.to_param }, session: valid_session
      expect(response).to(be_successful)
    end
  end

  describe "POST #create" do
    context "with valid params" do
      it "creates a new Payment" do
        expect do
          post(:create, params: { payment: valid_attributes }, session: valid_session)
        end.to(change(Payment, :count).by(1))
      end

      it "redirects to the created payment" do
        post :create, params: { payment: valid_attributes }, session: valid_session
        expect(response).to(redirect_to(Payment.last))
      end

      it "responds with JSON format" do
        post :create, params: { payment: valid_attributes, format: :json }, session: valid_session
        expect(response.content_type).to(include("application/json"))
        expect(response).to(have_http_status(:created))
        expect(response.body).not_to(be_empty)
        parsed_response = response.parsed_body
        expect(parsed_response).to(have_key("id"))
      end
    end

    context "with invalid params" do
      it "renders a response with 422 status (i.e. to display the 'new' template)" do
        post :create, params: { payment: invalid_attributes }, session: valid_session
        expect(response).to(have_http_status(:unprocessable_content))
      end

      it "responds with JSON format and errors" do
        post :create, params: { payment: invalid_attributes, format: :json }, session: valid_session
        expect(response.content_type).to(include("application/json"))
        expect(response).to(have_http_status(:unprocessable_content))
        parsed_response = response.parsed_body
        expect(parsed_response).to(be_a(Hash))
        expect(parsed_response).not_to(be_empty)
      end
    end
  end

  describe "PUT #update" do
    context "with valid params" do
      let(:new_attributes) do
        {
          date: Time.zone.today + 1,
          status: "paid",
          amount: 20.0,
          description: "Updated payment",
        }
      end

      it "updates the requested payment" do
        payment = payments(:weekend_payment)
        put :update, params: { id: payment.to_param, payment: new_attributes }, session: valid_session
        payment.reload
        expect(payment.date).to(eq(Time.zone.today + 1))
        expect(payment.status).to(eq("paid"))
        expect(payment.amount).to(eq(20.0))
        expect(payment.description).to(eq("Updated payment"))
      end

      it "redirects to the payment" do
        payment = payments(:weekend_payment)
        put :update, params: { id: payment.to_param, payment: new_attributes }, session: valid_session
        expect(response).to(have_http_status(:see_other))
        expect(response).to(redirect_to(payment))
      end

      it "responds with JSON format" do
        payment = payments(:weekend_payment)
        put :update, params: { id: payment.to_param, payment: new_attributes, format: :json }, session: valid_session
        expect(response.content_type).to(include("application/json"))
        expect(response).to(have_http_status(:ok))
        expect(response.body).not_to(be_empty)
        parsed_response = response.parsed_body
        expect(parsed_response).to(have_key("id"))
      end
    end

    context "with invalid params" do
      it "renders a response with 422 status (i.e. to display the 'edit' template)" do
        payment = payments(:weekend_payment)
        put :update, params: { id: payment.to_param, payment: invalid_attributes }, session: valid_session
        expect(response).to(have_http_status(:unprocessable_content))
      end

      it "responds with JSON format and errors" do
        payment = payments(:weekend_payment)
        put :update, params: { id: payment.to_param, payment: invalid_attributes, format: :json },
                     session: valid_session
        expect(response.content_type).to(include("application/json"))
        expect(response).to(have_http_status(:unprocessable_content))
        parsed_response = response.parsed_body
        expect(parsed_response).to(be_a(Hash))
        expect(parsed_response).not_to(be_empty)
      end
    end
  end

  describe "DELETE #destroy" do
    it "destroys the requested payment" do
      payment = payments(:weekend_payment)
      expect do
        delete(:destroy, params: { id: payment.to_param }, session: valid_session)
      end.to(change(Payment, :count).by(-1))
    end

    it "redirects to the payments list" do
      payment = payments(:weekend_payment)
      delete :destroy, params: { id: payment.to_param }, session: valid_session
      expect(response).to(have_http_status(:see_other))
      expect(response).to(redirect_to(payments_path))
    end

    it "responds with JSON format" do
      payment = payments(:weekend_payment)
      delete :destroy, params: { id: payment.to_param, format: :json }, session: valid_session
      expect(response).to(have_http_status(:no_content))
    end
  end
end
