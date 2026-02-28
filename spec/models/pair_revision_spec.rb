require 'rails_helper'

RSpec.describe PairRevision, type: :model do
  describe "associations" do
    it { should belong_to(:aligned_pair) }
  end

  describe "auto-creation on pair update" do
    it "creates a revision when aligned pair text is updated" do
      pair = create(:aligned_pair, text_from: "original source", text_to: "original target", alignment_type: "1-1")

      expect {
        pair.update!(text_from: "updated source", change_reason: "manual_edit")
      }.to change(PairRevision, :count).by(1)

      revision = PairRevision.last
      expect(revision.text_from_was).to eq("original source")
      expect(revision.text_to_was).to eq("original target")
      expect(revision.alignment_type_was).to eq("1-1")
      expect(revision.change_reason).to eq("manual_edit")
    end
  end
end
