require "rails_helper"

RSpec.describe "Api::Dashboard", type: :request do
  let(:member) { create(:user) }
  let(:librarian) { create(:user, :librarian) }

  it "returns dashboard for member" do
    get "/api/dashboard", headers: auth_headers_for(member)
    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body).to include("borrowed_books", "overdue_books")
  end

  it "returns dashboard for librarian" do
    get "/api/dashboard", headers: auth_headers_for(librarian)
    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body).to include(
      "total_books",
      "total_borrowed_books",
      "books_due_today",
      "overdue_borrows",
      "members_with_overdue"
    )
  end
end
