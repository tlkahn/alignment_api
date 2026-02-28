class Alignment < ApplicationRecord
  belongs_to :document_from, class_name: "Document"
  belongs_to :document_to, class_name: "Document"
  has_many :aligned_pairs, dependent: :destroy

  validates :lang_from, presence: true
  validates :lang_to, presence: true
  validates :name, presence: true

  scope :for_language_pair, ->(from, to) { where(lang_from: from, lang_to: to) }
end
