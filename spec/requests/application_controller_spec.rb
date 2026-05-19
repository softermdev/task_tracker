require 'rails_helper'

RSpec.describe "ApplicationController", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let!(:other_project) { create(:project, owner: other_user) }

  describe "Access Denied handling for JSON requests" do
    before do
      sign_in user
    end

    it "renders a 403 Forbidden with JSON error message" do
      get project_path(other_project, format: :json)
      expect(response).to have_http_status(:forbidden)
      expect(JSON.parse(response.body)["error"]).to be_present
    end
  end

  describe "Devise parameter sanitization" do
    it "allows signing up with a name parameter" do
      expect {
        post user_registration_path, params: {
          user: {
            email: "newsignup@example.com",
            name: "New Registrant",
            password: "password123",
            password_confirmation: "password123"
          }
        }
      }.to change(User, :count).by(1)
      expect(User.last.name).to eq("New Registrant")
    end

    it "allows updating account with a name parameter" do
      sign_in user
      put user_registration_path, params: {
        user: {
          current_password: "password123",
          name: "Updated via Devise"
        }
      }
      expect(user.reload.name).to eq("Updated via Devise")
    end
  end
end
