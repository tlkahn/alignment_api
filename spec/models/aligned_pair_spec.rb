require 'rails_helper'

RSpec.describe AlignedPair, type: :model do
  describe "validations" do
    subject { create(:aligned_pair) }

    it { should validate_presence_of(:position) }
    it { should validate_presence_of(:text_from) }
    it { should validate_presence_of(:text_to) }
    it { should validate_presence_of(:alignment_type) }
    it { should validate_uniqueness_of(:position).scoped_to(:alignment_id) }
  end

  describe "associations" do
    it { should belong_to(:alignment).counter_cache(true) }
    it { should have_many(:pair_sentences).dependent(:destroy) }
    it { should have_many(:pair_revisions).dependent(:destroy) }
  end

  describe "scopes" do
    let(:alignment) { create(:alignment) }
    let!(:pair_1_1) { create(:aligned_pair, alignment: alignment, alignment_type: "1-1", position: 0) }
    let!(:pair_1_2) { create(:aligned_pair, alignment: alignment, alignment_type: "1-2", position: 1) }
    let!(:pair_2_1) { create(:aligned_pair, alignment: alignment, alignment_type: "2-1", position: 2) }
    let!(:pair_2_3) { create(:aligned_pair, alignment: alignment, alignment_type: "2-3", position: 3) }

    it ".one_to_one returns 1-1 pairs" do
      expect(AlignedPair.one_to_one).to eq([pair_1_1])
    end

    it ".one_to_many returns 1-N pairs" do
      expect(AlignedPair.one_to_many).to eq([pair_1_2])
    end

    it ".many_to_one returns N-1 pairs" do
      expect(AlignedPair.many_to_one).to eq([pair_2_1])
    end

    it ".many_to_many returns N-M pairs (N>1, M>1)" do
      expect(AlignedPair.many_to_many).to eq([pair_2_3])
    end

    it ".by_type filters by alignment_type" do
      expect(AlignedPair.by_type("1-2")).to eq([pair_1_2])
    end
  end

  describe "search scopes" do
    let(:alignment) { create(:alignment) }
    let!(:pair) { create(:aligned_pair, alignment: alignment, text_from: "hello world", text_to: "bonjour le monde", position: 0) }

    it ".search_text finds by full-text search" do
      results = AlignedPair.search_text("hello")
      expect(results).to include(pair)
    end

    it ".search_fuzzy finds by ILIKE" do
      results = AlignedPair.search_fuzzy("hell")
      expect(results).to include(pair)
    end
  end

  describe "counter cache" do
    it "increments alignment aligned_pairs_count" do
      alignment = create(:alignment)
      expect { create(:aligned_pair, alignment: alignment, position: 0) }.to change { alignment.reload.aligned_pairs_count }.by(1)
    end
  end
end
