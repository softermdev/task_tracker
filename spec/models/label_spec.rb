require 'rails_helper'

RSpec.describe Label, type: :model do
  describe "associations" do
    it "belongs to project" do
      association = Label.reflect_on_association(:project)
      expect(association.macro).to eq(:belongs_to)
    end

    it "has many task_labels" do
      association = Label.reflect_on_association(:task_labels)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end

    it "has many tasks through task_labels" do
      association = Label.reflect_on_association(:tasks)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:through]).to eq(:task_labels)
    end
  end

  describe "validations" do
    it "is valid with valid attributes" do
      label = build(:label)
      expect(label).to be_valid
    end

    it "is invalid without a name" do
      label = build(:label, name: nil)
      expect(label).not_to be_valid
    end

    it "is invalid with a name shorter than 2 characters" do
      label = build(:label, name: "a")
      expect(label).not_to be_valid
    end

    it "is invalid with a name longer than 50 characters" do
      label = build(:label, name: "a" * 51)
      expect(label).not_to be_valid
    end

    it "is valid with a nil color" do
      label = build(:label, color: nil)
      expect(label).to be_valid
    end

    it "is invalid with an invalid color format" do
      invalid_colors = ["3b82f6", "#3b82f", "#3b82f6a", "#3b82fG", "red"]
      invalid_colors.each do |color|
        label = build(:label, color: color)
        expect(label).not_to be_valid
      end
    end

    it "is valid with a valid hex color" do
      label = build(:label, color: "#ABCDEF")
      expect(label).to be_valid
    end

    it "is invalid without a project" do
      label = build(:label, project: nil)
      expect(label).not_to be_valid
    end
  end
end
