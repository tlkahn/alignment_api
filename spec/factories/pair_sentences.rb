FactoryBot.define do
  factory :pair_sentence do
    aligned_pair
    sentence
    direction { "from" }
    ordinal { 0 }
  end
end
