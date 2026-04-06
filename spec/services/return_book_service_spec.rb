require 'rails_helper'

RSpec.describe ReturnBookService do
  let(:borrow) { create(:borrow) }

  it "marks as returned" do
    described_class.new(borrow).call

    expect(borrow.reload.returned_at).to be_present
  end
end