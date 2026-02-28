class DocumentSerializer
  include Alba::Resource

  attributes :id, :lang, :name, :sentences_count, :created_at, :updated_at
end
