class BorrowBookService
  def initialize(user, book)
    @user = user
    @book = book
  end

  def call
    raise "No copies available" if unavailable?
    raise "Already borrowed" if already_borrowed?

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