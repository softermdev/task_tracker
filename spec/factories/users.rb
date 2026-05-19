FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password123" }
    password_confirmation { "password123" }
    name { "Test User" }
    admin { false }
    # sequence(:deleted_at) { |n| nil }
    # association :task

    trait :admin do
      admin { true }
    end
  end
end
