require 'rails_helper'

RSpec.describe ApplicationJob, type: :job do
  it "exists" do
    expect(described_class).to be < ActiveJob::Base
  end
end
