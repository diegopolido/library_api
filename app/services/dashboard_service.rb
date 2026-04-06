class DashboardService
  def initialize(user)
    @user = user
  end

  def call
    if @user.librarian?
      librarian_data
    else
      member_data
    end
  end

  private

  def librarian_data
    due_today_scope = Borrow.where(returned_at: nil).where(due_date: Date.current.all_day)
    overdue_scope = Borrow.where(returned_at: nil).where("due_date < ?", Time.current)

    {
      total_books: Book.count,
      total_borrowed_books: Borrow.where(returned_at: nil).count,
      books_due_today: due_today_scope.includes(:book, :user).map { |b| borrow_json(b) },
      overdue_borrows: overdue_scope.includes(:book, :user).map { |b| borrow_json(b) },
      members_with_overdue: members_with_overdue(overdue_scope)
    }
  end

  def members_with_overdue(overdue_scope)
    member_ids = overdue_scope.distinct.pluck(:user_id)
    User.where(id: member_ids).includes(:borrows).map do |member|
      member_overdue = overdue_scope.where(user_id: member.id).includes(:book)
      {
        id: member.id,
        email: member.email,
        overdue_borrows: member_overdue.map { |b| borrow_json(b) }
      }
    end
  end

  def member_data
    borrows = @user.borrows.where(returned_at: nil).includes(:book)
    overdue = borrows.where("due_date < ?", Time.current)

    {
      borrowed_books: borrows.map { |b| borrow_json(b) },
      overdue_books: overdue.map { |b| borrow_json(b) }
    }
  end

  def borrow_json(borrow)
    borrow.as_json(
      only: [:id, :borrowed_at, :due_date, :returned_at, :user_id, :book_id],
      include: {
        book: { only: [:id, :title, :author, :genre, :isbn] },
        user: { only: [:id, :email, :role] }
      }
    )
  end
end
