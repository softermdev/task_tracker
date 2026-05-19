FactoryBot.define do
  factory :comment do
    association :user
    association :task
    content { "This is a comment." }
  end
end
