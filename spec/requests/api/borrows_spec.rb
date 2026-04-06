require "rails_helper"

RSpec.describe "Api::Borrows", type: :request do
  let(:member) { create(:user) }
  let(:librarian) { create(:user, :librarian) }
  let(:book) { create(:book, total_copies: 1) }

  describe "POST /api/borrows" do
    it "creates borrow as member" do
      post "/api/borrows",
           params: { book_id: book.id },
           headers: auth_headers_for(member),
           as: :json
      expect(response).to have_http_status(:created)
    end

    it "returns 404 when book is missing" do
      post "/api/borrows",
           params: { book_id: 0 },
           headers: auth_headers_for(member),
           as: :json
      expect(response).to have_http_status(:not_found)
    end

    it "returns 422 when already borrowed" do
      create(:borrow, user: member, book: book, returned_at: nil)
      post "/api/borrows",
           params: { book_id: book.id },
           headers: auth_headers_for(member),
           as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "forbids librarian from borrowing" do
      post "/api/borrows",
           params: { book_id: book.id },
           headers: auth_headers_for(librarian),
           as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "POST /api/borrows/:id/return" do
    let(:borrow) { create(:borrow, book: book, user: member) }

    it "marks returned as librarian" do
      post "/api/borrows/#{borrow.id}/return", headers: auth_headers_for(librarian), as: :json
      expect(response).to have_http_status(:ok)
      expect(borrow.reload.returned_at).to be_present
    end

    it "forbids member" do
      post "/api/borrows/#{borrow.id}/return", headers: auth_headers_for(member), as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "GET /api/borrows" do
    it "scopes to own borrows for member" do
      other = create(:user)
      create(:borrow, user: member, book: book)
      create(:borrow, user: other, book: create(:book, isbn: "unique-#{SecureRandom.hex(4)}"))

      get "/api/borrows", headers: auth_headers_for(member)
      ids = JSON.parse(response.body).map { |b| b["user_id"] }.uniq
      expect(ids).to eq([member.id])
    end

    it "returns all borrows for librarian" do
      create(:borrow, user: member, book: book)
      get "/api/borrows", headers: auth_headers_for(librarian)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(1)
    end
  end

  describe "DELETE /api/borrows/:id" do
    let!(:borrow) { create(:borrow, user: member, book: book) }

    it "destroys as librarian" do
      expect {
        delete "/api/borrows/#{borrow.id}", headers: auth_headers_for(librarian)
      }.to change(Borrow, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end

    it "forbids member" do
      delete "/api/borrows/#{borrow.id}", headers: auth_headers_for(member)
      expect(response).to have_http_status(:forbidden)
    end
  end
end
