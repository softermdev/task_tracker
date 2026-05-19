require 'rails_helper'

RSpec.describe ProjectMember, type: :model do
  describe "associations" do
    it "belongs to user" do
      association = ProjectMember.reflect_on_association(:user)
      expect(association.macro).to eq(:belongs_to)
    end

    it "belongs to project" do
      association = ProjectMember.reflect_on_association(:project)
      expect(association.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "is valid with valid attributes" do
      project_member = build(:project_member)
      expect(project_member).to be_valid
    end

    it "is invalid without a user" do
      project_member = build(:project_member, user: nil)
      expect(project_member).not_to be_valid
    end

    it "is invalid without a project" do
      project_member = build(:project_member, project: nil)
      expect(project_member).not_to be_valid
    end

    it "validates uniqueness of user scoped to project" do
      user = create(:user)
      project = create(:project)
      create(:project_member, user: user, project: project)
      
      duplicate = build(:project_member, user: user, project: project)
      expect(duplicate).not_to be_valid
    end

    it "validates role inclusion" do
      project_member = build(:project_member, role: "invalid")
      expect(project_member).not_to be_valid
      
      project_member.role = "owner"
      expect(project_member).to be_valid
    end
  end

  describe "scopes" do
    let!(:owner_member) { create(:project_member, role: 'owner') }
    let!(:regular_member) { create(:project_member, role: 'member') }

    describe ".owners" do
      it "returns owner members" do
        expect(ProjectMember.owners).to include(owner_member)
        expect(ProjectMember.owners).not_to include(regular_member)
      end
    end

    describe ".members" do
      it "returns regular members" do
        expect(ProjectMember.members).to include(regular_member)
        expect(ProjectMember.members).not_to include(owner_member)
      end
    end
  end
end
