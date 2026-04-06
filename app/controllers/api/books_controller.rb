class Api::BooksController < AdminApplicationController
  before_action :set_book, only: [:show, :update, :destroy]

  def index
    authorize Book
    books = Book.all
    if params[:query].present?
      q = "%#{params[:query].to_s.strip}%"
      books = books.where(
        "title ILIKE :q OR author ILIKE :q OR genre ILIKE :q",
        q: q
      )
    end
    render json: books
  end

  def show
    authorize @book
    render json: @book
  end

  def create
    authorize Book
    book = Book.create!(book_params)
    render json: book, status: :created
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
  end

  def update
    authorize @book
    @book.update!(book_params)
    render json: @book
  rescue ActiveRecord::RecordInvalid => e
    render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
  end

  def destroy
    authorize @book
    @book.destroy!
    head :no_content
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

  def book_params
    params.require(:book).permit(:title, :author, :genre, :isbn, :total_copies)
  end
end
