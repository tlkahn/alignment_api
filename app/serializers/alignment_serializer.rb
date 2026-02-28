class AlignmentSerializer
  include Alba::Resource

  attributes :id, :lang_from, :lang_to, :name, :model_info, :metadata, :aligned_pairs_count, :created_at, :updated_at

  one :document_from, resource: DocumentSerializer
  one :document_to, resource: DocumentSerializer
end
