require 'rails_helper'

RSpec.describe AlignmentStatsService do
  let(:alignment) { create(:alignment) }
  let!(:pair1) { create(:aligned_pair, alignment: alignment, position: 0, text_from: "Hello.", text_to: "Bonjour.", alignment_type: "1-1") }
  let!(:pair2) { create(:aligned_pair, alignment: alignment, position: 1, text_from: "How are you?", text_to: "Comment allez-vous? Bien.", alignment_type: "1-2") }
  let!(:pair3) { create(:aligned_pair, alignment: alignment, position: 2, text_from: "Goodbye.", text_to: "Au revoir.", alignment_type: "1-1") }

  it "returns correct total pairs" do
    stats = AlignmentStatsService.call(alignment)
    expect(stats[:total_pairs]).to eq(3)
  end

  it "returns type distribution" do
    stats = AlignmentStatsService.call(alignment)
    expect(stats[:type_distribution]).to eq("1-1" => 2, "1-2" => 1)
  end

  it "calculates one_to_one_percentage" do
    stats = AlignmentStatsService.call(alignment)
    expect(stats[:one_to_one_percentage]).to eq(66.67)
  end

  it "calculates avg source and target lengths" do
    stats = AlignmentStatsService.call(alignment)
    expect(stats[:avg_source_length]).to be > 0
    expect(stats[:avg_target_length]).to be > 0
  end
end
