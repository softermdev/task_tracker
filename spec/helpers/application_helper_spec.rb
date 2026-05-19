require 'rails_helper'

RSpec.describe ApplicationHelper, type: :helper do
  describe "#user_display_name" do
    it "returns user name if present" do
      user = build(:user, name: "Alice", email: "alice@example.com")
      expect(helper.user_display_name(user)).to eq("Alice")
    end

    it "returns capitalized email prefix if name is blank" do
      user = build(:user, name: "", email: "bob@example.com")
      expect(helper.user_display_name(user)).to eq("Bob")
    end
  end

  describe "#user_initial" do
    it "returns first letter of name if name is present" do
      user = build(:user, name: "Alice", email: "alice@example.com")
      expect(helper.user_initial(user)).to eq("A")
    end

    it "returns first letter of email if name is blank" do
      user = build(:user, name: "", email: "bob@example.com")
      expect(helper.user_initial(user)).to eq("B")
    end
  end
end
