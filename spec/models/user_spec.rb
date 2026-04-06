require 'rails_helper'

RSpec.describe User, type: :model do
  it "is valid with valid attributes" do
    expect(build(:user)).to be_valid
  end

  it "is invalid without email" do
    expect(build(:user, email: nil)).not_to be_valid
  end

  it "is invalid without password" do
    expect(build(:user, password: nil)).not_to be_valid
  end

  it "has default role as member" do
    user = create(:user)
    expect(user.role).to eq("member")
  end

  it "can be a librarian" do
    user = create(:user, :librarian)
    expect(user.librarian?).to be true
  end
end
