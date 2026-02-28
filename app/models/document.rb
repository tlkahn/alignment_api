class Document < ApplicationRecord
  has_many :sentences, dependent: :destroy
  has_many :alignments_as_source, class_name: "Alignment", foreign_key: :document_from_id, dependent: :destroy
  has_many :alignments_as_target, class_name: "Alignment", foreign_key: :document_to_id, dependent: :destroy

  validates :lang, presence: true
  validates :name, presence: true
end
