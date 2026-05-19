require 'rails_helper'

RSpec.describe Role, type: :model do
  describe "associations" do
    it "belongs to resource (optional and polymorphic)" do
      association = Role.reflect_on_association(:resource)
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:polymorphic]).to be true
      expect(association.options[:optional]).to be true
    end

    it "has and belongs to many users" do
      association = Role.reflect_on_association(:users)
      expect(association.macro).to eq(:has_and_belongs_to_many)
      expect(association.options[:join_table]).to eq(:users_roles)
    end
  end

  describe "validations" do
    it "is valid with valid attributes" do
      role = Role.new(name: "admin")
      expect(role).to be_valid
    end

    it "validates resource_type inclusion" do
      role = Role.new(name: "admin", resource_type: "InvalidClass")
      expect(role).not_to be_valid
    end
  end
end
