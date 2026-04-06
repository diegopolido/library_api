require 'rails_helper'

RSpec.describe Book, type: :model do
  it "is valid with valid attributes" do
    expect(build(:book)).to be_valid
  end

  it "is invalid without title" do
    expect(build(:book, title: nil)).not_to be_valid
  end

  it "does not allow duplicate ISBN" do
    create(:book, isbn: "123")
    expect(build(:book, isbn: "123")).not_to be_valid
  end
end