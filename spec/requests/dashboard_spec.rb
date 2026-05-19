require 'rails_helper'

RSpec.describe "Dashboard", type: :request do
  let(:user) { create(:user) }

  context "when not authenticated" do
    it "redirects to the login page" do
      get root_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when authenticated" do
    before do
      sign_in user
    end

    it "renders the dashboard successfully" do
      get root_path
      expect(response).to have_http_status(:ok)
    end
  end
end
