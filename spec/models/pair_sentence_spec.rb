require 'rails_helper'

RSpec.describe PairSentence, type: :model do
  describe "validations" do
    subject { create(:pair_sentence) }

    it { should validate_presence_of(:direction) }
    it { should validate_inclusion_of(:direction).in_array(%w[from to]) }
    it { should validate_presence_of(:ordinal) }
    it { should validate_uniqueness_of(:ordinal).scoped_to([:aligned_pair_id, :direction]) }
  end

  describe "associations" do
    it { should belong_to(:aligned_pair) }
    it { should belong_to(:sentence) }
  end
end
