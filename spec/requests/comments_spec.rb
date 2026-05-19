require 'rails_helper'

RSpec.describe "Comments", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let!(:project) { create(:project, owner: user) }
  let!(:task) { create(:task, project: project, creator: user) }

  context "when not authenticated" do
    it "redirects to login" do
      post project_task_comments_path(project, task), params: { comment: { content: "Nice task!" } }
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when authenticated" do
    before do
      sign_in user
    end

    describe "POST /projects/:project_id/tasks/:task_id/comments" do
      it "creates a comment successfully with valid content" do
        expect {
          post project_task_comments_path(project, task), params: { comment: { content: "This is a great comment!" } }
        }.to change(Comment, :count).by(1)
        expect(response).to redirect_to(project_task_path(project, task))
        expect(flash[:notice]).to eq('Comment was successfully created.')
      end

      it "redirects with alert if comment is invalid (empty)" do
        expect {
          post project_task_comments_path(project, task), params: { comment: { content: "" } }
        }.not_to change(Comment, :count)
        expect(response).to redirect_to(project_task_path(project, task))
        expect(flash[:alert]).to eq('Failed to create comment.')
      end
    end

    describe "DELETE /projects/:project_id/tasks/:task_id/comments/:id" do
      let!(:comment) { create(:comment, task: task, user: user) }
      let!(:other_comment) { create(:comment, task: task, user: other_user) }

      it "deletes own comment successfully" do
        expect {
          delete project_task_comment_path(project, task, comment)
        }.to change(Comment, :count).by(-1)
        expect(response).to redirect_to(project_task_path(project, task))
        expect(flash[:notice]).to eq('Comment was successfully deleted.')
      end

      it "denies deleting other users' comments" do
        expect {
          delete project_task_comment_path(project, task, other_comment)
        }.not_to change(Comment, :count)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
