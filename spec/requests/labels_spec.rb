require 'rails_helper'

RSpec.describe "Labels", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let!(:project) { create(:project, owner: user) }

  context "when not authenticated" do
    it "redirects to login" do
      post project_labels_path(project), params: { label: { name: "Bug", color: "#FF0000" } }
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when authenticated" do
    before do
      sign_in user
    end

    describe "POST /projects/:project_id/labels" do
      it "creates a label successfully with valid attributes" do
        expect {
          post project_labels_path(project), params: { label: { name: "Bug", color: "#FF0000" } }
        }.to change(Label, :count).by(1)
        expect(response).to redirect_to(project)
        expect(flash[:notice]).to eq('Label was successfully created.')
      end

      it "redirects with alert if label parameters are invalid (name too short)" do
        expect {
          post project_labels_path(project), params: { label: { name: "A", color: "#FF0000" } }
        }.not_to change(Label, :count)
        expect(response).to redirect_to(project)
        expect(flash[:alert]).to eq('Failed to create label.')
      end
    end

    describe "DELETE /projects/:project_id/labels/:id" do
      let!(:label) { create(:label, project: project) }

      it "deletes label successfully" do
        expect {
          delete project_label_path(project, label)
        }.to change(Label, :count).by(-1)
        expect(response).to redirect_to(project)
        expect(flash[:notice]).to eq('Label was successfully deleted.')
      end

      it "denies access for other users" do
        sign_out user
        sign_in other_user
        expect {
          delete project_label_path(project, label)
        }.not_to change(Label, :count)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
