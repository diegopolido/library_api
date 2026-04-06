class Api::BorrowsController < AdminApplicationController
  before_action :set_borrow, only: [:show, :return, :destroy]

  def index
    borrows = policy_scope(Borrow).includes(:book, :user)

    render json: borrows.as_json(
      only: [:id, :borrowed_at, :due_date, :returned_at, :user_id, :book_id],
      include: { book: {}, user: { only: [:id, :email, :role] } }
    ), status: :ok
  end

  def show
    authorize @borrow
    render json: @borrow.as_json(
      only: [:id, :borrowed_at, :due_date, :returned_at, :user_id, :book_id],
      include: { book: {}, user: { only: [:id, :email, :role] } }
    ), status: :ok
  end

  def create
    book = Book.find_by(id: params[:book_id])
    unless book
      render json: { error: "Book not found" }, status: :not_found
      return
    end

    authorize Borrow
    borrow = BorrowBookService.new(current_user, book).call

    render json: borrow.as_json(
      only: [:id, :borrowed_at, :due_date, :returned_at, :user_id, :book_id],
      include: { book: {} }
    ), status: :created
  rescue BorrowBookService::AlreadyBorrowedError, BorrowBookService::NoCopiesAvailableError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def return
    authorize @borrow, :return?
    ReturnBookService.new(@borrow).call

    render json: @borrow.as_json(
      only: [:id, :borrowed_at, :due_date, :returned_at, :user_id, :book_id],
      include: { book: {}, user: { only: [:id, :email, :role] } }
    ), status: :ok
  end

  def destroy
    authorize @borrow
    @borrow.destroy!
    head :no_content
  end

  private

  def set_borrow
    @borrow = Borrow.find(params[:id])
  end
end
