class ReturnBookService
  def initialize(borrow)
    @borrow = borrow
  end

  def call
    @borrow.update!(returned_at: Time.current)
  end
end