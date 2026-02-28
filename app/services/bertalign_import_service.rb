class BertalignImportService
  def self.call(params)
    new(params).call
  end

  def initialize(params)
    @params = params
  end

  def call
    ActiveRecord::Base.transaction do
      create_documents
      create_sentences
      create_alignment
      parse_alignment_tuples
      create_aligned_pairs
      create_pair_sentences
      @alignment
    end
  end

  private

  def create_documents
    @src_doc = Document.create!(
      lang: @params[:src_lang],
      name: @params[:src_name] || "source"
    )
    @tgt_doc = Document.create!(
      lang: @params[:tgt_lang],
      name: @params[:tgt_name] || "target"
    )
  end

  def create_sentences
    now = Time.current

    src_records = @params[:src_sents].each_with_index.map do |text, i|
      { document_id: @src_doc.id, position: i, text: text, created_at: now, updated_at: now }
    end
    tgt_records = @params[:tgt_sents].each_with_index.map do |text, i|
      { document_id: @tgt_doc.id, position: i, text: text, created_at: now, updated_at: now }
    end

    Sentence.insert_all!(src_records)
    Sentence.insert_all!(tgt_records)

    # Update counter caches
    Document.reset_counters(@src_doc.id, :sentences)
    Document.reset_counters(@tgt_doc.id, :sentences)

    # Index sentences by position for quick lookup
    @src_sentences = @src_doc.sentences.order(:position).index_by(&:position)
    @tgt_sentences = @tgt_doc.sentences.order(:position).index_by(&:position)
  end

  def create_alignment
    @alignment = Alignment.create!(
      document_from: @src_doc,
      document_to: @tgt_doc,
      lang_from: @params[:src_lang],
      lang_to: @params[:tgt_lang],
      name: @params[:name] || "#{@params[:src_lang]}-#{@params[:tgt_lang]}",
      model_info: "bertalign",
      metadata: @params[:metadata] || {}
    )
  end

  def parse_alignment_tuples
    @tuples = if @params[:alignment_result]
                @params[:alignment_result].map do |entry|
                  [entry[:src_indices] || entry["src_indices"], entry[:tgt_indices] || entry["tgt_indices"]]
                end
              elsif @params[:alignment_text]
                parse_text_format(@params[:alignment_text])
              else
                raise ArgumentError, "Must provide either alignment_result or alignment_text"
              end
  end

  def parse_text_format(text)
    text.strip.split("\n").map do |line|
      src_part, tgt_part = line.split(":")
      src_indices = src_part.scan(/\d+/).map(&:to_i)
      tgt_indices = tgt_part.scan(/\d+/).map(&:to_i)
      [src_indices, tgt_indices]
    end
  end

  def create_aligned_pairs
    now = Time.current

    pair_records = @tuples.each_with_index.map do |tuple, position|
      src_indices, tgt_indices = tuple
      src_texts = src_indices.map { |i| @src_sentences.fetch(i).text }
      tgt_texts = tgt_indices.map { |i| @tgt_sentences.fetch(i).text }

      {
        alignment_id: @alignment.id,
        position: position,
        text_from: src_texts.join(" "),
        text_to: tgt_texts.join(" "),
        alignment_type: "#{src_indices.size}-#{tgt_indices.size}",
        created_at: now,
        updated_at: now
      }
    end

    result = AlignedPair.insert_all!(pair_records, returning: [:id, :position])
    @pair_id_by_position = result.rows.to_h { |id, pos| [pos, id] }

    Alignment.reset_counters(@alignment.id, :aligned_pairs)
  end

  def create_pair_sentences
    now = Time.current
    ps_records = []

    @tuples.each_with_index do |tuple, position|
      src_indices, tgt_indices = tuple
      pair_id = @pair_id_by_position[position]

      src_indices.each_with_index do |sent_pos, ordinal|
        ps_records << {
          aligned_pair_id: pair_id,
          sentence_id: @src_sentences.fetch(sent_pos).id,
          direction: "from",
          ordinal: ordinal,
          created_at: now,
          updated_at: now
        }
      end

      tgt_indices.each_with_index do |sent_pos, ordinal|
        ps_records << {
          aligned_pair_id: pair_id,
          sentence_id: @tgt_sentences.fetch(sent_pos).id,
          direction: "to",
          ordinal: ordinal,
          created_at: now,
          updated_at: now
        }
      end
    end

    ps_records.each_slice(1000) do |batch|
      PairSentence.insert_all!(batch)
    end
  end
end
