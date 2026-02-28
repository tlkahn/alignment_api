class Sentence < ApplicationRecord
  belongs_to :document, counter_cache: true
  has_many :pair_sentences, dependent: :destroy

  validates :position, presence: true, uniqueness: { scope: :document_id }
  validates :text, presence: true
end
