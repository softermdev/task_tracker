require 'rails_helper'

RSpec.describe Setting, type: :model do
  describe "associations" do
    it "belongs to user" do
      association = Setting.reflect_on_association(:user)
      expect(association.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "is valid with valid attributes" do
      user = create(:user)
      setting = user.setting
      expect(setting).to be_valid
    end

    it "is invalid without a user" do
      # Disabling callback or using an orphaned user
      setting = build(:setting, user: nil)
      expect(setting).not_to be_valid
    end

    it "validates uniqueness of user" do
      user = create(:user)
      setting = build(:setting, user: user)
      expect(setting).not_to be_valid
    end

    it "validates theme inclusion" do
      user = create(:user)
      setting = user.setting
      setting.theme = "invalid"
      expect(setting).not_to be_valid
      
      setting.theme = "dark"
      expect(setting).to be_valid
    end

    it "validates language inclusion" do
      user = create(:user)
      setting = user.setting
      setting.language = "invalid"
      expect(setting).not_to be_valid
      
      setting.language = "th"
      expect(setting).to be_valid
    end
  end
end
