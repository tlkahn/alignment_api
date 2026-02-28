require 'rails_helper'

RSpec.describe AlignmentExportService do
  let(:alignment) { create(:alignment, lang_from: "en", lang_to: "fr", name: "test") }
  let!(:pair1) { create(:aligned_pair, alignment: alignment, position: 0, text_from: "Hello.", text_to: "Bonjour.", alignment_type: "1-1") }
  let!(:pair2) { create(:aligned_pair, alignment: alignment, position: 1, text_from: "Goodbye.", text_to: "Au revoir.", alignment_type: "1-1") }

  describe "JSON export" do
    it "returns valid JSON with alignment metadata and pairs" do
      result = JSON.parse(AlignmentExportService.call(alignment, format_type: "json"))
      expect(result["alignment"]["name"]).to eq("test")
      expect(result["alignment"]["pairs"].size).to eq(2)
      expect(result["alignment"]["pairs"][0]["text_from"]).to eq("Hello.")
    end
  end

  describe "TXT export" do
    it "returns tab-separated lines" do
      result = AlignmentExportService.call(alignment, format_type: "txt")
      lines = result.split("\n")
      expect(lines[0]).to eq("Hello.\tBonjour.")
      expect(lines[1]).to eq("Goodbye.\tAu revoir.")
    end
  end

  describe "TMX export" do
    it "returns valid TMX XML" do
      result = AlignmentExportService.call(alignment, format_type: "tmx")
      doc = Nokogiri::XML(result)
      expect(doc.at_xpath("//tmx")).to be_present
      tus = doc.xpath("//tu")
      expect(tus.size).to eq(2)
      expect(tus[0].at_xpath("tuv[@xml:lang='en']/seg").text).to eq("Hello.")
      expect(tus[0].at_xpath("tuv[@xml:lang='fr']/seg").text).to eq("Bonjour.")
    end
  end

  it "raises on unknown format" do
    expect { AlignmentExportService.call(alignment, format_type: "csv") }.to raise_error(ArgumentError)
  end
end
