require 'rails_helper'
require 'cancan/matchers'

RSpec.describe Ability, type: :model do
  subject(:ability) { Ability.new(user) }

  context "when user is an admin" do
    let(:user) { create(:user, admin: true) }

    it "can manage everything" do
      expect(ability).to be_able_to(:manage, :all)
    end
  end

  context "when user is a guest (not logged in)" do
    let(:user) { nil }

    it "cannot do anything" do
      expect(ability).not_to be_able_to(:manage, :all)
      expect(ability).not_to be_able_to(:read, Project.new)
    end
  end

  context "when user is a regular logged-in user" do
    let(:user) { create(:user) }
    let(:other_user) { create(:user) }

    describe "Setting abilities" do
      it "can manage their own settings" do
        expect(ability).to be_able_to(:manage, user.setting)
      end

      it "cannot manage other users' settings" do
        expect(ability).not_to be_able_to(:manage, other_user.setting)
      end
    end

    describe "Project abilities" do
      let(:owned_project) { create(:project, owner: user) }
      let(:member_project) { create(:project, owner: other_user) }
      let(:other_project) { create(:project, owner: other_user) }

      before do
        member_project.add_member(user)
      end

      it "can read projects they own or are members of" do
        expect(ability).to be_able_to(:read, owned_project)
        expect(ability).to be_able_to(:read, member_project)
        expect(ability).not_to be_able_to(:read, other_project)
      end

      it "can create projects" do
        expect(ability).to be_able_to(:create, Project)
      end

      it "can update projects they own" do
        expect(ability).to be_able_to(:update, owned_project)
        expect(ability).not_to be_able_to(:update, member_project)
      end

      it "can destroy projects they own" do
        expect(ability).to be_able_to(:destroy, owned_project)
        expect(ability).not_to be_able_to(:destroy, member_project)
      end
    end

    describe "ProjectMember abilities" do
      let(:owned_project) { create(:project, owner: user) }
      let(:other_project) { create(:project, owner: other_user) }
      let(:pm_owned) { build(:project_member, project: owned_project) }
      let(:pm_other) { build(:project_member, project: other_project) }

      it "can create project members for their own project" do
        expect(ability).to be_able_to(:create, pm_owned)
        expect(ability).not_to be_able_to(:create, pm_other)
      end

      it "can destroy project members for their own project" do
        expect(ability).to be_able_to(:destroy, pm_owned)
        expect(ability).not_to be_able_to(:destroy, pm_other)
      end
    end

    describe "Task abilities" do
      let(:owned_project) { create(:project, owner: user) }
      let(:member_project) { create(:project, owner: other_user) }
      let(:other_project) { create(:project, owner: other_user) }

      let(:task_owned) { create(:task, project: owned_project) }
      let(:task_member) { create(:task, project: member_project) }
      let(:task_other) { create(:task, project: other_project) }

      before do
        member_project.add_member(user)
      end

      it "can read and create tasks in projects they own or are members of" do
        expect(ability).to be_able_to(:read, task_owned)
        expect(ability).to be_able_to(:read, task_member)
        expect(ability).not_to be_able_to(:read, task_other)

        expect(ability).to be_able_to(:create, task_owned)
        expect(ability).to be_able_to(:create, task_member)
        expect(ability).not_to be_able_to(:create, task_other)
      end

      it "can update tasks in projects they own or are members of" do
        expect(ability).to be_able_to(:update, task_owned)
        expect(ability).to be_able_to(:update, task_member)
        expect(ability).not_to be_able_to(:update, task_other)
      end

      it "can destroy tasks only in projects they own" do
        expect(ability).to be_able_to(:destroy, task_owned)
        expect(ability).not_to be_able_to(:destroy, task_member)
        expect(ability).not_to be_able_to(:destroy, task_other)
      end
    end

    describe "Label abilities" do
      let(:owned_project) { create(:project, owner: user) }
      let(:member_project) { create(:project, owner: other_user) }
      let(:other_project) { create(:project, owner: other_user) }

      let(:label_owned) { create(:label, project: owned_project) }
      let(:label_member) { create(:label, project: member_project) }
      let(:label_other) { create(:label, project: other_project) }

      before do
        member_project.add_member(user)
      end

      it "can manage labels in projects they own or are members of" do
        expect(ability).to be_able_to(:manage, label_owned)
        expect(ability).to be_able_to(:manage, label_member)
        expect(ability).not_to be_able_to(:manage, label_other)
      end
    end

    describe "Comment abilities" do
      let(:owned_project) { create(:project, owner: user) }
      let(:member_project) { create(:project, owner: other_user) }
      let(:other_project) { create(:project, owner: other_user) }

      let(:task_owned) { create(:task, project: owned_project) }
      let(:task_member) { create(:task, project: member_project) }
      let(:task_other) { create(:task, project: other_project) }

      let(:comment_owned) { create(:comment, task: task_owned, user: other_user) }
      let(:comment_member) { create(:comment, task: task_member, user: other_user) }
      let(:comment_other) { create(:comment, task: task_other, user: other_user) }

      let(:my_comment) { create(:comment, task: task_other, user: user) }

      before do
        member_project.add_member(user)
      end

      it "can read and create comments in tasks of projects they own or are members of" do
        expect(ability).to be_able_to(:read, comment_owned)
        expect(ability).to be_able_to(:read, comment_member)
        expect(ability).not_to be_able_to(:read, comment_other)

        expect(ability).to be_able_to(:create, comment_owned)
        expect(ability).to be_able_to(:create, comment_member)
        expect(ability).not_to be_able_to(:create, comment_other)
      end

      it "can update and destroy comments they created" do
        expect(ability).to be_able_to(:update, my_comment)
        expect(ability).not_to be_able_to(:update, comment_owned)

        expect(ability).to be_able_to(:destroy, my_comment)
        expect(ability).not_to be_able_to(:destroy, comment_owned)
      end
    end
  end
end
