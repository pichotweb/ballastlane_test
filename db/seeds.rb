# frozen_string_literal: true

puts "Seeding database..."

librarian = User.find_or_create_by!(email: "librarian@library.com") do |user|
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = :librarian
end

member_alice = User.find_or_create_by!(email: "alice@library.com") do |user|
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = :member
end

member_bob = User.find_or_create_by!(email: "bob@library.com") do |user|
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = :member
end

books_data = [
  { title: "The Great Gatsby",       author: "F. Scott Fitzgerald", genre: "Classic Fiction",   isbn: "978-0-7432-7356-5", total_copies: 3 },
  { title: "To Kill a Mockingbird",  author: "Harper Lee",          genre: "Classic Fiction",   isbn: "978-0-06-112008-4", total_copies: 2 },
  { title: "1984",                   author: "George Orwell",       genre: "Dystopian Fiction", isbn: "978-0-452-28423-4", total_copies: 4 },
  { title: "Pride and Prejudice",    author: "Jane Austen",         genre: "Classic Fiction",   isbn: "978-0-14-143951-8", total_copies: 2 },
  { title: "The Catcher in the Rye", author: "J.D. Salinger",       genre: "Literary Fiction",  isbn: "978-0-316-76948-0", total_copies: 3 },
  { title: "Brave New World",        author: "Aldous Huxley",       genre: "Dystopian Fiction", isbn: "978-0-06-085052-4", total_copies: 2 },
  { title: "The Hobbit",             author: "J.R.R. Tolkien",      genre: "Fantasy",           isbn: "978-0-547-92822-7", total_copies: 5 },
  { title: "Dune",                   author: "Frank Herbert",       genre: "Science Fiction",   isbn: "978-0-441-17271-9", total_copies: 3 },
  { title: "The Alchemist",          author: "Paulo Coelho",        genre: "Fiction",           isbn: "978-0-06-231500-7", total_copies: 4 },
  { title: "Sapiens",                author: "Yuval Noah Harari",   genre: "Non-Fiction",       isbn: "978-0-06-231609-7", total_copies: 2 }
]

books = books_data.map do |attributes|
  Book.find_or_create_by!(isbn: attributes[:isbn]) do |book|
    book.assign_attributes(attributes)
  end
end

now = Time.current
today_start = now.beginning_of_day
today_end   = now.end_of_day

# Active borrowings ─────────────────────────────────────────────────────────

# Alice: active, not yet due
Borrowing.find_or_create_by!(user: member_alice, book: books[0], returned_at: nil) do |b|
  b.borrowed_at = now - 5.days
  b.due_date    = now + 9.days
end

# Alice: overdue
Borrowing.find_or_create_by!(user: member_alice, book: books[2], returned_at: nil) do |b|
  b.borrowed_at = now - 20.days
  b.due_date    = now - 6.days
end

# Alice: due today
Borrowing.find_or_create_by!(user: member_alice, book: books[4], returned_at: nil) do |b|
  b.borrowed_at = now - 14.days
  b.due_date    = today_end
end

# Bob: active, not yet due
Borrowing.find_or_create_by!(user: member_bob, book: books[6], returned_at: nil) do |b|
  b.borrowed_at = now - 3.days
  b.due_date    = now + 11.days
end

# Bob: due today
Borrowing.find_or_create_by!(user: member_bob, book: books[8], returned_at: nil) do |b|
  b.borrowed_at = now - 14.days
  b.due_date    = today_end
end

# Returned borrowings ───────────────────────────────────────────────────────

# Alice: 1 returned
Borrowing.find_or_create_by!(user: member_alice, book: books[3]) do |b|
  b.borrowed_at = now - 40.days
  b.due_date    = now - 26.days
  b.returned_at = now - 28.days
end

# Bob: 2 returned
Borrowing.find_or_create_by!(user: member_bob, book: books[1]) do |b|
  b.borrowed_at = now - 30.days
  b.due_date    = now - 16.days
  b.returned_at = now - 18.days
end

Borrowing.find_or_create_by!(user: member_bob, book: books[7]) do |b|
  b.borrowed_at = now - 50.days
  b.due_date    = now - 36.days
  b.returned_at = now - 38.days
end

puts "Done! Created:"
puts "  Users:     #{User.count} (1 librarian, #{User.where(role: :member).count} members)"
puts "  Books:     #{Book.count}"
puts "  Borrowings: #{Borrowing.count} total"
puts "             #{Borrowing.active.count} active"
puts "             #{Borrowing.due_today.count} due today"
puts "             #{Borrowing.overdue.count} overdue"
puts "             #{Borrowing.returned.count} returned"
puts ""
puts "Demo credentials:"
puts "  Librarian: librarian@library.com / password123"
puts "  Member:    alice@library.com / password123"
puts "  Member:    bob@library.com / password123"
