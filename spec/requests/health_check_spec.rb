require "rails_helper"

RSpec.describe "health check" do
  it "answers /up instead of looking for an album with that slug" do
    get "/up"

    expect(response).to have_http_status(:ok)
  end

  it "does not generate an album" do
    expect { get "/up" }.not_to change(Record, :count)
  end
end
