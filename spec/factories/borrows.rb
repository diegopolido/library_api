FactoryBot.define do
  factory :borrow do
    user { nil }
    book { nil }
    borrowed_at { "2026-04-06 14:29:06" }
    due_date { "2026-04-06 14:29:06" }
    returned_at { "2026-04-06 14:29:06" }
  end
end
