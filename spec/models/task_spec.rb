require 'rails_helper'

RSpec.describe Task, type: :model do
  describe "associations" do
    it "belongs to project" do
      association = Task.reflect_on_association(:project)
      expect(association.macro).to eq(:belongs_to)
    end

    it "belongs to creator" do
      association = Task.reflect_on_association(:creator)
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:class_name]).to eq('User')
    end

    it "belongs to assignee" do
      association = Task.reflect_on_association(:assignee)
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:class_name]).to eq('User')
      expect(association.options[:optional]).to be true
    end

    it "has many task_labels" do
      association = Task.reflect_on_association(:task_labels)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end

    it "has many labels through task_labels" do
      association = Task.reflect_on_association(:labels)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:through]).to eq(:task_labels)
    end

    it "has many comments" do
      association = Task.reflect_on_association(:comments)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end
  end

  describe "validations" do
    it "is valid with valid attributes" do
      task = build(:task)
      expect(task).to be_valid
    end

    it "is invalid without a title" do
      task = build(:task, title: nil)
      expect(task).not_to be_valid
    end

    it "is invalid with a title shorter than 3 characters" do
      task = build(:task, title: "ab")
      expect(task).not_to be_valid
    end

    it "is invalid with a title longer than 200 characters" do
      task = build(:task, title: "a" * 201)
      expect(task).not_to be_valid
    end

    it "is invalid with an invalid status" do
      task = build(:task, status: "invalid")
      expect(task).not_to be_valid
    end

    it "is invalid with an invalid priority" do
      task = build(:task, priority: "invalid")
      expect(task).not_to be_valid
    end

    it "is invalid without a project" do
      task = build(:task, project: nil)
      expect(task).not_to be_valid
    end

    it "is invalid without a creator" do
      task = build(:task, creator: nil)
      expect(task).not_to be_valid
    end
  end

  describe "callbacks" do
    let(:project) { create(:project) }
    let(:assignee) { create(:user) }

    it "adds assignee to project members if not already a member" do
      expect(project.member?(assignee)).to be false
      create(:task, project: project, assignee: assignee)
      expect(project.reload.member?(assignee)).to be true
    end
  end

  describe "scopes" do
    let(:user1) { create(:user) }
    let(:user2) { create(:user) }
    let!(:active_task) { create(:task, deleted_at: nil, status: "todo", priority: "medium", assignee: user1, creator: user2) }
    let!(:archived_task) { create(:task, deleted_at: Time.current) }
    let!(:overdue_task) { create(:task, due_date: Date.today - 1.day, status: "todo") }

    describe ".active" do
      it "returns active tasks" do
        expect(Task.active).to include(active_task)
        expect(Task.active).not_to include(archived_task)
      end
    end

    describe ".archived" do
      it "returns archived tasks" do
        expect(Task.archived).to include(archived_task)
        expect(Task.archived).not_to include(active_task)
      end
    end

    describe ".by_status" do
      it "returns tasks with requested status" do
        expect(Task.by_status("todo")).to include(active_task)
      end
    end

    describe ".by_priority" do
      it "returns tasks with requested priority" do
        expect(Task.by_priority("medium")).to include(active_task)
      end
    end

    describe ".assigned_to" do
      it "returns tasks assigned to requested user" do
        expect(Task.assigned_to(user1)).to include(active_task)
      end
    end

    describe ".created_by" do
      it "returns tasks created by requested user" do
        expect(Task.created_by(user2)).to include(active_task)
      end
    end

    describe ".overdue" do
      it "returns overdue tasks" do
        expect(Task.overdue).to include(overdue_task)
        expect(Task.overdue).not_to include(active_task)
      end
    end
  end

  describe "methods" do
    let(:task) { create(:task) }
    let(:user) { create(:user) }
    let(:label) { create(:label, project: task.project) }

    describe "#assign_to" do
      it "assigns the task to the user" do
        task.assign_to(user)
        expect(task.reload.assignee).to eq(user)
      end
    end

    describe "#add_label" do
      it "adds the label to the task" do
        task.add_label(label)
        expect(task.labels).to include(label)
      end
    end

    describe "#remove_label" do
      it "removes the label from the task" do
        task.add_label(label)
        task.remove_label(label)
        expect(task.labels).not_to include(label)
      end
    end

    describe "#overdue?" do
      it "returns true if task is overdue" do
        task.update(due_date: Date.today - 1.day, status: "todo")
        expect(task.overdue?).to be true
      end

      it "returns false if task is not overdue" do
        task.update(due_date: Date.today + 1.day, status: "todo")
        expect(task.overdue?).to be false
      end

      it "returns false if task is done" do
        task.update(due_date: Date.today - 1.day, status: "done")
        expect(task.overdue?).to be false
      end
    end
  end
end
