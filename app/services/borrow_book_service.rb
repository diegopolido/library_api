class BorrowBookService
  class Error < StandardError; end
  class AlreadyBorrowedError < Error; end
  class NoCopiesAvailableError < Error; end

  def initialize(user, book)
    @user = user
    @book = book
  end

  def call
    raise AlreadyBorrowedError, "Already borrowed" if already_borrowed?
    raise NoCopiesAvailableError, "No copies available" if unavailable?

    Borrow.create!(
      user: @user,
      book: @book,
      borrowed_at: Time.current,
      due_date: 2.weeks.from_now
    )
  end

  private

  def unavailable?
    @book.borrows.where(returned_at: nil).count >= @book.total_copies
  end

  def already_borrowed?
    @user.borrows.where(book: @book, returned_at: nil).exists?
  end
end
