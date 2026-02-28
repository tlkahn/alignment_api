FactoryBot.define do
  factory :sentence do
    document
    sequence(:position) { |n| n }
    text { Faker::Lorem.sentence }
  end
end
