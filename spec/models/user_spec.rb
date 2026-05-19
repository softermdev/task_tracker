require 'rails_helper'

RSpec.describe User, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      user = build(:user)
      expect(user).to be_valid
    end

    it "is invalid without an email" do
      user = build(:user, email: nil)
      expect(user).not_to be_valid
    end

    it "is invalid with a duplicate email" do
      create(:user, email: "duplicate@example.com")
      user2 = build(:user, email: "duplicate@example.com")
      expect(user2).not_to be_valid
    end

    it "is invalid with a name longer than 50 characters" do
      user = build(:user, name: "a" * 51)
      expect(user).not_to be_valid
    end

    it "is valid with a blank name" do
      user = build(:user, name: "")
      expect(user).to be_valid
    end
  end

  describe "associations" do
    let(:user) { create(:user) }

    it "has one setting and destroys it when user is destroyed" do
      setting = user.setting
      expect(setting).to be_present
      expect { user.destroy }.to change(Setting, :count).by(-1)
    end

    it "has many owned_projects and destroys them when user is destroyed" do
      association = User.reflect_on_association(:owned_projects)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
      expect(association.options[:class_name]).to eq('Project')
      expect(association.options[:foreign_key]).to eq('owner_id')
    end

    it "has many project_members and destroys them when user is destroyed" do
      project = create(:project)
      create(:project_member, user: user, project: project)
      expect(user.project_members.count).to eq(1)
      expect { user.destroy }.to change(ProjectMember, :count).by(-1)
    end

    it "has many projects through project_members" do
      project = create(:project)
      create(:project_member, user: user, project: project)
      expect(user.projects).to include(project)
    end

    it "has many created_tasks and nullifies creator_id when user is destroyed" do
      association = User.reflect_on_association(:created_tasks)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:nullify)
      expect(association.options[:class_name]).to eq('Task')
      expect(association.options[:foreign_key]).to eq('creator_id')
    end

    it "has many assigned_tasks and nullifies assignee_id when user is destroyed" do
      project = create(:project)
      task = create(:task, assignee: user, project: project)
      expect(user.assigned_tasks.count).to eq(1)
      expect { user.destroy }.to change { task.reload.assignee_id }.to(nil)
    end

    it "has many comments and destroys them when user is destroyed" do
      association = User.reflect_on_association(:comments)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end
  end

  describe "callbacks" do
    it "creates a default setting after user creation" do
      expect { create(:user) }.to change(Setting, :count).by(1)
    end
  end

  describe "scopes" do
    describe ".admins" do
      it "returns only admin users" do
        admin_user = create(:user, admin: true)
        regular_user = create(:user, admin: false)
        expect(User.admins).to include(admin_user)
        expect(User.admins).not_to include(regular_user)
      end
    end
  end

  describe "instance methods" do
    let(:user) { create(:user) }

    describe "#admin?" do
      it "returns true if the user is an admin" do
        user.admin = true
        expect(user.admin?).to be true
      end

      it "returns false if the user is not an admin" do
        user.admin = false
        expect(user.admin?).to be false
      end
    end

    describe "#owner_of?" do
      it "returns true if the user is the owner of the project" do
        project = create(:project, owner: user)
        expect(user.owner_of?(project)).to be true
      end

      it "returns false if the user is not the owner of the project" do
        project = create(:project)
        expect(user.owner_of?(project)).to be false
      end
    end

    describe "#member_of?" do
      it "returns true if the user is a member of the project" do
        project = create(:project)
        create(:project_member, user: user, project: project)
        expect(user.member_of?(project)).to be true
      end

      it "returns false if the user is not a member of the project" do
        project = create(:project)
        expect(user.member_of?(project)).to be false
      end
    end
  end

  describe "authentication" do
    it "allows a user to log in with correct credentials" do
      puts "Admin: admin@example.com / password123"
      user = create(:user, email: 'admin@example.com', password: 'password123', password_confirmation: 'password123')
      expect(user.valid_password?('password123')).to be true
    end
  end
end
