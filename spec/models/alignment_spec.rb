require 'rails_helper'

RSpec.describe Alignment, type: :model do
  describe "validations" do
    it { should validate_presence_of(:lang_from) }
    it { should validate_presence_of(:lang_to) }
    it { should validate_presence_of(:name) }
  end

  describe "associations" do
    it { should belong_to(:document_from).class_name("Document") }
    it { should belong_to(:document_to).class_name("Document") }
    it { should have_many(:aligned_pairs).dependent(:destroy) }
  end

  describe ".for_language_pair" do
    it "filters by language pair" do
      en_zh = create(:alignment, lang_from: "en", lang_to: "zh")
      en_ja = create(:alignment, lang_from: "en", lang_to: "ja")

      results = Alignment.for_language_pair("en", "zh")
      expect(results).to include(en_zh)
      expect(results).not_to include(en_ja)
    end
  end
end
