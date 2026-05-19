require 'rails_helper'

RSpec.describe "Api::V1::Projects", type: :request do
  describe "GET /api/v1/projects" do
    let!(:project) { create(:project) }

    it "returns all projects as JSON" do
      get api_v1_projects_path
      expect(response).to have_http_status(200)
      projects = JSON.parse(response.body)
      expect(projects.size).to eq(1)
    end
  end

  describe "private methods" do
    let(:controller) { Api::V1::ProjectsController.new }

    it "permits project params" do
      params = ActionController::Parameters.new(project: { name: "A", description: "B" })
      allow(controller).to receive(:params).and_return(params)
      expect(controller.send(:project_params).to_h).to eq({ "name" => "A", "description" => "B" })
    end

    it "renders error if project not found" do
      allow(controller).to receive(:params).and_return({ id: 99999 })
      expect(controller).to receive(:render).with(json: { error: "Project not found" }, status: :not_found)
      controller.send(:set_project)
    end

    it "finds project if exists" do
      project = create(:project)
      allow(controller).to receive(:params).and_return({ id: project.id })
      controller.send(:set_project)
      expect(controller.instance_variable_get(:@project)).to eq(project)
    end
  end
end
