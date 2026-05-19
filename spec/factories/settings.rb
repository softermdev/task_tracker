FactoryBot.define do
  factory :setting do
    association :user
    theme { "light" }
    language { "en" }
  end
end
