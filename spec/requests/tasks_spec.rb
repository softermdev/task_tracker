require 'rails_helper'

RSpec.describe "Tasks", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let!(:project) { create(:project, owner: user) }
  let!(:other_project) { create(:project, owner: other_user) }
  let!(:task) { create(:task, project: project, creator: user) }
  let!(:other_task) { create(:task, project: other_project, creator: other_user) }

  context "when not authenticated" do
    it "redirects to login for all actions" do
      get project_tasks_path(project)
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when authenticated" do
    before do
      sign_in user
    end

    describe "GET /projects/:project_id/tasks" do
      it "renders the task list successfully" do
        get project_tasks_path(project)
        expect(response).to have_http_status(:ok)
      end

      it "denies access to other users' projects" do
        get project_tasks_path(other_project)
        expect(response).to redirect_to(root_path)
      end
    end

    describe "GET /projects/:project_id/tasks/:id" do
      it "renders task details" do
        get project_task_path(project, task)
        expect(response).to have_http_status(:ok)
      end
    end

    describe "GET /projects/:project_id/tasks/new" do
      it "renders the new task form" do
        get new_project_task_path(project)
        expect(response).to have_http_status(:ok)
      end
    end

    describe "POST /projects/:project_id/tasks" do
      it "creates a task with valid attributes" do
        expect {
          post project_tasks_path(project), params: { task: { title: "New Task Title", status: "todo" } }
        }.to change(Task, :count).by(1)
        expect(response).to redirect_to([project, Task.last])
      end

      it "does not create a task with invalid attributes" do
        expect {
          post project_tasks_path(project), params: { task: { title: "", status: "todo" } }
        }.not_to change(Task, :count)
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    describe "GET /projects/:project_id/tasks/:id/edit" do
      it "renders the edit task form" do
        get edit_project_task_path(project, task)
        expect(response).to have_http_status(:ok)
      end
    end

    describe "PATCH /projects/:project_id/tasks/:id" do
      it "updates the task successfully with HTML format" do
        patch project_task_path(project, task), params: { task: { title: "Updated Title" } }
        expect(response).to redirect_to([project, task])
        expect(task.reload.title).to eq("Updated Title")
      end

      it "updates the task successfully with JSON format" do
        patch project_task_path(project, task, format: :json), params: { task: { status: "in_progress" } }
        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)["success"]).to be true
      end

      it "fails to update with invalid attributes (HTML)" do
        patch project_task_path(project, task), params: { task: { title: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "fails to update with invalid attributes (JSON)" do
        patch project_task_path(project, task, format: :json), params: { task: { title: "" } }
        expect(response).to have_http_status(:unprocessable_entity)
        expect(JSON.parse(response.body)["success"]).to be false
      end
    end

    describe "DELETE /projects/:project_id/tasks/:id" do
      it "deletes the task" do
        delete project_task_path(project, task)
        expect(response).to redirect_to(project_tasks_url(project))
        expect(task.reload.deleted_at).to be_present
      end

      it "denies deleting other users' tasks" do
        delete project_task_path(other_project, other_task)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
