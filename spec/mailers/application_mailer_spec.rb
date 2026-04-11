require "rails_helper"

RSpec.describe ApplicationMailer, type: :mailer do
  it "inherits from ActionMailer::Base and keeps the default sender" do
    expect(described_class < ActionMailer::Base).to be(true)
    expect(described_class.default[:from]).to eq("from@example.com")
  end
end