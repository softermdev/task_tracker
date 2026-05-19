require 'rails_helper'

RSpec.describe "Projects", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let!(:project) { create(:project, owner: user) }
  let!(:other_project) { create(:project, owner: other_user) }

  context "when not authenticated" do
    it "redirects to login for all actions" do
      get projects_path
      expect(response).to redirect_to(new_user_session_path)

      get project_path(project)
      expect(response).to redirect_to(new_user_session_path)

      get new_project_path
      expect(response).to redirect_to(new_user_session_path)

      post projects_path, params: { project: { name: "New Project" } }
      expect(response).to redirect_to(new_user_session_path)

      get edit_project_path(project)
      expect(response).to redirect_to(new_user_session_path)

      patch project_path(project), params: { project: { name: "Updated Project" } }
      expect(response).to redirect_to(new_user_session_path)

      delete project_path(project)
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when authenticated" do
    before do
      sign_in user
    end

    describe "GET /projects" do
      it "renders the project list successfully" do
        get projects_path
        expect(response).to have_http_status(:ok)
      end
    end

    describe "GET /projects/:id" do
      it "renders own project details successfully" do
        get project_path(project)
        expect(response).to have_http_status(:ok)
      end

      it "denies access to other users' projects" do
        get project_path(other_project)
        expect(response).to redirect_to(root_path)
      end
    end

    describe "GET /projects/new" do
      it "renders new project page" do
        get new_project_path
        expect(response).to have_http_status(:ok)
      end
    end

    describe "POST /projects" do
      it "creates a project with valid parameters and redirects" do
        expect {
          post projects_path, params: { project: { name: "My Project", description: "Awesome Project" } }
        }.to change(Project, :count).by(1)
        expect(response).to redirect_to(Project.last)
      end

      it "does not create a project with invalid parameters" do
        expect {
          post projects_path, params: { project: { name: "", description: "" } }
        }.not_to change(Project, :count)
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    describe "GET /projects/:id/edit" do
      it "renders the edit page for own project" do
        get edit_project_path(project)
        expect(response).to have_http_status(:ok)
      end
    end

    describe "PATCH /projects/:id" do
      it "updates the project successfully" do
        patch project_path(project), params: { project: { name: "Updated Project Name" } }
        expect(response).to redirect_to(project)
        expect(project.reload.name).to eq("Updated Project Name")
      end

      it "does not update with invalid parameters" do
        patch project_path(project), params: { project: { name: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    describe "DELETE /projects/:id" do
      it "deletes (soft-deletes) own project" do
        delete project_path(project)
        expect(response).to redirect_to(projects_path)
        expect(project.reload.deleted_at).to be_present
      end

      it "denies deleting other users' projects" do
        delete project_path(other_project)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
