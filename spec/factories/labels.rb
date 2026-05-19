FactoryBot.define do
  factory :label do
    association :project
    sequence(:name) { |n| "Label #{n}" }
    color { "#3b82f6" }
  end
end
