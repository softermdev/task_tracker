require 'rails_helper'

RSpec.describe "Api::V1::Tasks", type: :request do
  describe "GET /api/v1/tasks" do
    let!(:task) { create(:task) }

    it "returns all tasks as JSON" do
      get api_v1_tasks_path
      expect(response).to have_http_status(200)
      tasks = JSON.parse(response.body)
      expect(tasks.size).to eq(1)
    end
  end

  describe "private methods" do
    let(:controller) { Api::V1::TasksController.new }

    it "permits task params" do
      params = ActionController::Parameters.new(task: { name: "A", description: "B" })
      allow(controller).to receive(:params).and_return(params)
      expect(controller.send(:task_params).to_h).to eq({ "name" => "A", "description" => "B" })
    end

    it "renders error if task not found" do
      allow(controller).to receive(:params).and_return({ id: 99999 })
      expect(controller).to receive(:render).with(json: { error: "Task not found" }, status: :not_found)
      controller.send(:set_task)
    end

    it "finds task if exists" do
      task = create(:task)
      allow(controller).to receive(:params).and_return({ id: task.id })
      controller.send(:set_task)
      expect(controller.instance_variable_get(:@task)).to eq(task)
    end
  end
end
