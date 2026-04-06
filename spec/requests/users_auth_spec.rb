require "rails_helper"

RSpec.describe "Users authentication (Devise + JWT)", type: :request do
  describe "POST /users" do
    it "registers and returns JWT in Authorization header" do
      post "/users",
           params: {
             user: {
               email: "newreader@example.com",
               password: "password123",
               password_confirmation: "password123"
             }
           },
           headers: json_headers,
           as: :json

      expect(response).to be_successful
      expect(response.headers["Authorization"]).to be_present
      expect(response.headers["Authorization"]).to start_with("Bearer ")
    end
  end

  describe "POST /users/sign_in" do
    let(:user) { create(:user, password: "password123") }

    it "returns JWT on valid credentials" do
      post "/users/sign_in",
           params: { user: { email: user.email, password: "password123" } },
           headers: json_headers,
           as: :json

      expect(response).to be_successful
      expect(response.headers["Authorization"]).to be_present
    end

    it "returns 401 on invalid credentials" do
      post "/users/sign_in",
           params: { user: { email: user.email, password: "wrong" } },
           headers: json_headers,
           as: :json

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "DELETE /users/sign_out" do
    let(:user) { create(:user, password: "password123") }

    it "revokes session with valid JWT" do
      headers = auth_headers_for(user)
      delete "/users/sign_out", headers: headers
      expect(response).to have_http_status(:no_content).or have_http_status(:ok)
    end
  end
end
