class AlignedPair < ApplicationRecord
  belongs_to :alignment, counter_cache: true
  has_many :pair_sentences, dependent: :destroy
  has_many :pair_revisions, dependent: :destroy

  has_many :source_pair_sentences, -> { where(direction: "from").order(:ordinal) }, class_name: "PairSentence"
  has_many :target_pair_sentences, -> { where(direction: "to").order(:ordinal) }, class_name: "PairSentence"
  has_many :source_sentences, through: :source_pair_sentences, source: :sentence
  has_many :target_sentences, through: :target_pair_sentences, source: :sentence

  validates :position, presence: true, uniqueness: { scope: :alignment_id }
  validates :text_from, presence: true
  validates :text_to, presence: true
  validates :alignment_type, presence: true

  scope :one_to_one, -> { where(alignment_type: "1-1") }
  scope :one_to_many, -> { where("alignment_type ~ ?", "^1-[2-9]") }
  scope :many_to_one, -> { where("alignment_type ~ ?", "^[2-9]-1$") }
  scope :many_to_many, -> { where("alignment_type ~ ?", "^[2-9]\\d*-[2-9]\\d*$") }
  scope :by_type, ->(type) { where(alignment_type: type) }
  scope :search_text, ->(query) { where("search_vector @@ plainto_tsquery('simple', ?)", query) }
  scope :search_fuzzy, ->(query) { where("text_from ILIKE :q OR text_to ILIKE :q", q: "%#{sanitize_sql_like(query)}%") }

  attr_accessor :change_reason

  before_update :record_revision, if: :text_changed?

  private

  def text_changed?
    text_from_changed? || text_to_changed? || alignment_type_changed?
  end

  def record_revision
    pair_revisions.build(
      text_from_was: text_from_was,
      text_to_was: text_to_was,
      alignment_type_was: alignment_type_was,
      change_reason: change_reason
    )
  end
end
