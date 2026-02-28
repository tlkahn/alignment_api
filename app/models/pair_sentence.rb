class PairSentence < ApplicationRecord
  belongs_to :aligned_pair
  belongs_to :sentence

  validates :direction, presence: true, inclusion: { in: %w[from to] }
  validates :ordinal, presence: true, uniqueness: { scope: [:aligned_pair_id, :direction] }
end
