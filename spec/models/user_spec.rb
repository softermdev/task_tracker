require 'rails_helper'

RSpec.describe User, type: :model do
  describe "validations" do
    it "is valid with valid attributes" do
      user = build(:user)
      expect(user).to be_valid
    end
  end

  describe "authentication" do
    it "allows a user to log in with correct credentials" do
      user = create(:user, email: 'admin@example.com', password: 'password123', password_confirmation: 'password123')
      expect(user.valid_password?('password123')).to be true
    end
  end
end
