require 'rails_helper'

RSpec.describe Project, type: :model do
  describe "associations" do
    it "belongs to owner" do
      association = Project.reflect_on_association(:owner)
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:class_name]).to eq('User')
    end

    it "has many project_members" do
      association = Project.reflect_on_association(:project_members)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end

    it "has many members through project_members" do
      association = Project.reflect_on_association(:members)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:through]).to eq(:project_members)
      expect(association.options[:source]).to eq(:user)
    end

    it "has many tasks" do
      association = Project.reflect_on_association(:tasks)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end

    it "has many labels" do
      association = Project.reflect_on_association(:labels)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end
  end

  describe "validations" do
    it "is valid with valid attributes" do
      project = build(:project)
      expect(project).to be_valid
    end

    it "is invalid without a name" do
      project = build(:project, name: nil)
      expect(project).not_to be_valid
    end

    it "is invalid with a name shorter than 3 characters" do
      project = build(:project, name: "ab")
      expect(project).not_to be_valid
    end

    it "is invalid with a name longer than 100 characters" do
      project = build(:project, name: "a" * 101)
      expect(project).not_to be_valid
    end

    it "is invalid without an owner" do
      project = build(:project, owner: nil)
      expect(project).not_to be_valid
    end
  end

  describe "scopes" do
    let!(:active_project) { create(:project) }
    let!(:archived_project) { create(:project, deleted_at: Time.current) }

    describe ".active" do
      it "returns active projects" do
        expect(Project.active).to include(active_project)
        expect(Project.active).not_to include(archived_project)
      end
    end

    describe ".archived" do
      it "returns archived projects" do
        expect(Project.archived).to include(archived_project)
        expect(Project.archived).not_to include(active_project)
      end
    end
  end

  describe "methods" do
    let(:project) { create(:project) }
    let(:user) { create(:user) }

    describe "#add_member" do
      it "adds a user as a member of the project" do
        expect { project.add_member(user) }.to change(ProjectMember, :count).by(1)
        expect(project.members).to include(user)
      end
    end

    describe "#remove_member" do
      it "removes a member from the project" do
        project.add_member(user)
        expect { project.remove_member(user) }.to change(ProjectMember, :count).by(-1)
        expect(project.members).not_to include(user)
      end
    end

    describe "#member?" do
      it "returns true if the user is the owner" do
        expect(project.member?(project.owner)).to be true
      end

      it "returns true if the user is a member" do
        project.add_member(user)
        expect(project.member?(user)).to be true
      end

      it "returns false if the user is neither owner nor member" do
        expect(project.member?(user)).to be false
      end
    end

    describe "#owner?" do
      it "returns true if the user is the owner" do
        expect(project.owner?(project.owner)).to be true
      end

      it "returns false if the user is not the owner" do
        expect(project.owner?(user)).to be false
      end
    end
  end
end
