require 'rails_helper'

RSpec.describe Document, type: :model do
  describe "validations" do
    it { should validate_presence_of(:lang) }
    it { should validate_presence_of(:name) }
  end

  describe "associations" do
    it { should have_many(:sentences).dependent(:destroy) }
    it { should have_many(:alignments_as_source).class_name("Alignment").with_foreign_key(:document_from_id).dependent(:destroy) }
    it { should have_many(:alignments_as_target).class_name("Alignment").with_foreign_key(:document_to_id).dependent(:destroy) }
  end

  it "creates a valid document" do
    doc = create(:document, lang: "en", name: "test.txt")
    expect(doc).to be_persisted
    expect(doc.sentences_count).to eq(0)
  end
end
