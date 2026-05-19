FactoryBot.define do
  factory :task do
    association :project
    association :creator, factory: :user
    sequence(:title) { |n| "Task #{n}" }
    status { "todo" }
    priority { "medium" }
  end
end
