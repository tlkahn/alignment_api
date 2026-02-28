require 'rails_helper'

RSpec.describe Sentence, type: :model do
  describe "validations" do
    subject { create(:sentence) }

    it { should validate_presence_of(:position) }
    it { should validate_presence_of(:text) }
    it { should validate_uniqueness_of(:position).scoped_to(:document_id) }
  end

  describe "associations" do
    it { should belong_to(:document).counter_cache(true) }
    it { should have_many(:pair_sentences).dependent(:destroy) }
  end

  it "increments document sentences_count" do
    doc = create(:document)
    expect { create(:sentence, document: doc, position: 0) }.to change { doc.reload.sentences_count }.by(1)
  end
end
