# Demo accounts (password: password123)
librarian = User.find_or_initialize_by(email: "librarian@library.demo")
librarian.assign_attributes(password: "password123", password_confirmation: "password123", role: :librarian)
librarian.save!

member = User.find_or_initialize_by(email: "member@library.demo")
member.assign_attributes(password: "password123", password_confirmation: "password123", role: :member)
member.save!

books_data = [
  { title: "The Pragmatic Programmer", author: "David Thomas", genre: "Technical", isbn: "978-0135957059", total_copies: 3 },
  { title: "Clean Code", author: "Robert C. Martin", genre: "Technical", isbn: "978-0132350884", total_copies: 2 },
  { title: "1984", author: "George Orwell", genre: "Fiction", isbn: "978-0451524935", total_copies: 4 },
  { title: "Sapiens", author: "Yuval Noah Harari", genre: "History", isbn: "978-0062316097", total_copies: 2 }
]

books_data.each do |attrs|
  Book.find_or_create_by!(isbn: attrs[:isbn]) do |b|
    b.assign_attributes(attrs)
  end
end

pragmatic = Book.find_by!(isbn: "978-0135957059")
unless member.borrows.exists?(book: pragmatic, returned_at: nil)
  Borrow.create!(
    user: member,
    book: pragmatic,
    borrowed_at: 10.days.ago,
    due_date: 4.days.from_now.beginning_of_day + 12.hours,
    returned_at: nil
  )
end

puts "Seeded demo users: librarian@library.demo, member@library.demo (password: password123)"
