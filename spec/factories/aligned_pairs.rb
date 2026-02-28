FactoryBot.define do
  factory :aligned_pair do
    alignment
    sequence(:position) { |n| n }
    text_from { Faker::Lorem.sentence }
    text_to { Faker::Lorem.sentence }
    alignment_type { "1-1" }
  end
end
