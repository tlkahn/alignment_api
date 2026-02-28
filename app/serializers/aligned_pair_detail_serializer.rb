class AlignedPairDetailSerializer
  include Alba::Resource

  attributes :id, :position, :text_from, :text_to, :alignment_type, :created_at, :updated_at

  many :source_sentences, resource: SentenceSerializer
  many :target_sentences, resource: SentenceSerializer
end
