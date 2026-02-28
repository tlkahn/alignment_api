FactoryBot.define do
  factory :pair_revision do
    aligned_pair
    text_from_was { "old source text" }
    text_to_was { "old target text" }
    alignment_type_was { "1-1" }
    change_reason { "manual_edit" }
  end
end
