require "rails_helper"

RSpec.describe DashboardService do
  let(:librarian) { create(:user, :librarian) }
  let(:member) { create(:user) }

  it "returns librarian data" do
    data = described_class.new(librarian).call

    expect(data).to include(
      :total_books,
      :total_borrowed_books,
      :books_due_today,
      :overdue_borrows,
      :members_with_overdue
    )
  end

  it "returns member data" do
    data = described_class.new(member).call

    expect(data).to include(:borrowed_books, :overdue_books)
  end

  it "lists members with overdue borrows for librarian" do
    book = create(:book, total_copies: 1)
    overdue_member = create(:user)
    create(:borrow, user: overdue_member, book: book, due_date: 1.day.ago, returned_at: nil)

    data = described_class.new(librarian).call
    emails = data[:members_with_overdue].pluck(:email)

    expect(emails).to include(overdue_member.email)
  end
end