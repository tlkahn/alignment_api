class AlignmentStatsService
  def self.call(alignment)
    new(alignment).call
  end

  def initialize(alignment)
    @alignment = alignment
  end

  def call
    pairs = @alignment.aligned_pairs

    type_distribution = pairs.group(:alignment_type).count
    total = pairs.count
    one_to_one_count = type_distribution["1-1"] || 0

    avg_lengths = pairs.pick(
      Arel.sql("AVG(LENGTH(text_from))"),
      Arel.sql("AVG(LENGTH(text_to))")
    )

    {
      total_pairs: total,
      type_distribution: type_distribution,
      one_to_one_percentage: total > 0 ? (one_to_one_count.to_f / total * 100).round(2) : 0,
      avg_source_length: avg_lengths[0]&.round(2)&.to_f || 0,
      avg_target_length: avg_lengths[1]&.round(2)&.to_f || 0,
      source_sentences_count: @alignment.document_from.sentences_count,
      target_sentences_count: @alignment.document_to.sentences_count
    }
  end
end
