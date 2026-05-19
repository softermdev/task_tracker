require 'rails_helper'

RSpec.describe TaskLabel, type: :model do
  describe "associations" do
    it "belongs to task" do
      association = TaskLabel.reflect_on_association(:task)
      expect(association.macro).to eq(:belongs_to)
    end

    it "belongs to label" do
      association = TaskLabel.reflect_on_association(:label)
      expect(association.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "is valid when task and label belong to the same project" do
      task_label = build(:task_label)
      expect(task_label).to be_valid
    end

    it "is invalid without a task" do
      task_label = build(:task_label, task: nil)
      expect(task_label).not_to be_valid
    end

    it "is invalid without a label" do
      task_label = build(:task_label, label: nil)
      expect(task_label).not_to be_valid
    end

    it "is invalid if task and label belong to different projects" do
      project1 = create(:project)
      project2 = create(:project)
      task = create(:task, project: project1)
      label = create(:label, project: project2)
      
      task_label = build(:task_label, task: task, label: label)
      expect(task_label).not_to be_valid
      expect(task_label.errors[:base]).to include("Task and Label must belong to the same project")
    end

    it "validates uniqueness of label for a task" do
      task_label = create(:task_label)
      duplicate = build(:task_label, task: task_label.task, label: task_label.label)
      expect(duplicate).not_to be_valid
    end
  end
end
