require 'rails_helper'

RSpec.describe Comment, type: :model do
  describe "associations" do
    it "belongs to user" do
      association = Comment.reflect_on_association(:user)
      expect(association.macro).to eq(:belongs_to)
    end

    it "belongs to task" do
      association = Comment.reflect_on_association(:task)
      expect(association.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "is valid with valid attributes" do
      comment = build(:comment)
      expect(comment).to be_valid
    end

    it "is invalid without content" do
      comment = build(:comment, content: nil)
      expect(comment).not_to be_valid
    end

    it "is invalid with empty content" do
      comment = build(:comment, content: "")
      expect(comment).not_to be_valid
    end

    it "is invalid with content longer than 5000 characters" do
      comment = build(:comment, content: "a" * 5001)
      expect(comment).not_to be_valid
    end

    it "is invalid without a user" do
      comment = build(:comment, user: nil)
      expect(comment).not_to be_valid
    end

    it "is invalid without a task" do
      comment = build(:comment, task: nil)
      expect(comment).not_to be_valid
    end
  end

  describe "scopes" do
    let!(:active_comment) { create(:comment) }
    let!(:archived_comment) { create(:comment, deleted_at: Time.current) }

    describe ".active" do
      it "returns active comments" do
        expect(Comment.active).to include(active_comment)
        expect(Comment.active).not_to include(archived_comment)
      end
    end

    describe ".recent" do
      it "returns comments ordered by created_at desc" do
        comment1 = create(:comment, created_at: 2.hours.ago)
        comment2 = create(:comment, created_at: 1.hour.ago)
        expect(Comment.recent.to_a).to include(comment2, comment1)
        expect(Comment.recent.index(comment2)).to be < Comment.recent.index(comment1)
      end
    end
  end
end
