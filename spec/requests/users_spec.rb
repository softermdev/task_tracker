require 'rails_helper'

RSpec.describe "Users", type: :request do
  let(:user) { create(:user, email: "myprofile@example.com", name: "Original Name") }
  let!(:other_user) { create(:user, email: "otheruser@example.com") }

  context "when not authenticated" do
    it "redirects to login" do
      get users_search_path
      expect(response).to redirect_to(new_user_session_path)

      get profile_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when authenticated" do
    before do
      sign_in user
    end

    describe "GET /users/search" do
      it "returns empty array if query length is less than 2" do
        get users_search_path, params: { query: "a" }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)["users"]).to eq([])
      end

      it "returns users matching query (excluding current user)" do
        get users_search_path, params: { query: "other" }
        expect(response).to have_http_status(:ok)
        users = JSON.parse(response.body)["users"]
        expect(users.size).to eq(1)
        expect(users.first["email"]).to eq("otheruser@example.com")
      end
    end

    describe "GET /profile" do
      it "renders the profile page" do
        get profile_path
        expect(response).to have_http_status(:ok)
      end
    end

    describe "PATCH /profile" do
      it "updates profile with valid attributes" do
        patch profile_path, params: { user: { name: "Updated Profile Name", email: "newemail@example.com" } }
        expect(response).to redirect_to(profile_path)
        expect(user.reload.name).to eq("Updated Profile Name")
        expect(user.reload.email).to eq("newemail@example.com")
      end

      it "does not update with invalid attributes" do
        patch profile_path, params: { user: { email: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
