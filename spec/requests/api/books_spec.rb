require "rails_helper"

RSpec.describe "Api::Books", type: :request do
  let(:librarian) { create(:user, :librarian) }
  let(:member) { create(:user) }

  describe "GET /api/books" do
    it "returns 401 without token" do
      get "/api/books", headers: json_headers
      expect(response).to have_http_status(:unauthorized)
    end

    it "lists books for any authenticated user" do
      create_list(:book, 2)
      get "/api/books", headers: auth_headers_for(member)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(2)
    end

    it "filters by query across title, author, and genre" do
      create(:book, title: "Alpha", author: "Other", genre: "Sci-Fi")
      create(:book, title: "Other", author: "Beta Smith", genre: "Drama")
      create(:book, title: "Gamma", author: "Other", genre: "History")

      get "/api/books", params: { query: "beta" }, headers: auth_headers_for(member)
      titles = JSON.parse(response.body).map { |b| b["title"] }
      expect(titles).to eq(["Other"])
    end
  end

  describe "POST /api/books" do
    it "creates a book as librarian" do
      expect {
        post "/api/books",
             params: { book: attributes_for(:book) },
             headers: auth_headers_for(librarian),
             as: :json
      }.to change(Book, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it "forbids member from creating" do
      post "/api/books",
           params: { book: attributes_for(:book) },
           headers: auth_headers_for(member),
           as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "GET /api/books/:id" do
    let(:book) { create(:book) }

    it "returns the book" do
      get "/api/books/#{book.id}", headers: auth_headers_for(member)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["id"]).to eq(book.id)
    end
  end

  describe "PATCH /api/books/:id" do
    let(:book) { create(:book, title: "Old") }

    it "updates as librarian" do
      patch "/api/books/#{book.id}",
            params: { book: { title: "New Title" } },
            headers: auth_headers_for(librarian),
            as: :json
      expect(response).to have_http_status(:ok)
      expect(book.reload.title).to eq("New Title")
    end

    it "forbids member" do
      patch "/api/books/#{book.id}",
            params: { book: { title: "Hack" } },
            headers: auth_headers_for(member),
            as: :json
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "DELETE /api/books/:id" do
    let!(:book) { create(:book) }

    it "destroys as librarian" do
      expect {
        delete "/api/books/#{book.id}", headers: auth_headers_for(librarian)
      }.to change(Book, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end

    it "forbids member" do
      delete "/api/books/#{book.id}", headers: auth_headers_for(member)
      expect(response).to have_http_status(:forbidden)
    end
  end
end
