require 'rails_helper'

RSpec.describe "ProjectMembers", type: :request do
  let(:owner) { create(:user) }
  let(:member) { create(:user) }
  let!(:project) { create(:project, owner: owner) }
  let(:other_user) { create(:user) }

  context "when not authenticated" do
    it "redirects to login" do
      post project_project_members_path(project), params: { email: member.email }
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when authenticated as project owner" do
    before do
      sign_in owner
    end

    describe "POST /projects/:project_id/project_members" do
      it "adds a member successfully if user exists" do
        expect {
          post project_project_members_path(project), params: { email: member.email }
        }.to change(ProjectMember, :count).by(1)
        expect(response).to redirect_to(project)
        expect(flash[:notice]).to eq('Member was successfully added.')
      end

      it "redirects with alert if user does not exist" do
        expect {
          post project_project_members_path(project), params: { email: "nonexistent@example.com" }
        }.not_to change(ProjectMember, :count)
        expect(response).to redirect_to(project)
        expect(flash[:alert]).to eq('User not found.')
      end

      it "redirects with alert if user is already a member" do
        create(:project_member, user: member, project: project)
        expect {
          post project_project_members_path(project), params: { email: member.email }
        }.not_to change(ProjectMember, :count)
        expect(response).to redirect_to(project)
        expect(flash[:alert]).to include('already a member of this project')
      end
    end

    describe "DELETE /projects/:project_id/project_members/:id" do
      let!(:project_member) { create(:project_member, user: member, project: project) }

      it "removes a member successfully" do
        expect {
          delete project_project_member_path(project, project_member)
        }.to change(ProjectMember, :count).by(-1)
        expect(response).to redirect_to(project)
        expect(flash[:notice]).to eq('Member was successfully removed.')
      end
    end
  end

  context "when authenticated as unauthorized user" do
    before do
      sign_in other_user
    end

    describe "POST /projects/:project_id/project_members" do
      it "denies access" do
        post project_project_members_path(project), params: { email: member.email }
        expect(response).to redirect_to(root_path)
      end
    end

    describe "DELETE /projects/:project_id/project_members/:id" do
      let!(:project_member) { create(:project_member, user: member, project: project) }

      it "denies access" do
        delete project_project_member_path(project, project_member)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
