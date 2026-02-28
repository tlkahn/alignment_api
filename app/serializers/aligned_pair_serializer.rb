class AlignedPairSerializer
  include Alba::Resource

  attributes :id, :position, :text_from, :text_to, :alignment_type, :created_at, :updated_at
end
