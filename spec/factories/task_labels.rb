FactoryBot.define do
  factory :task_label do
    transient do
      project { create(:project) }
    end

    task { association :task, project: project }
    label { association :label, project: project }
  end
end
