class AlignmentExportService
  def self.call(alignment, format_type:)
    new(alignment, format_type).call
  end

  def initialize(alignment, format_type)
    @alignment = alignment
    @format_type = format_type
  end

  def call
    case @format_type
    when "json" then export_json
    when "txt" then export_txt
    when "tmx" then export_tmx
    else raise ArgumentError, "Unknown format: #{@format_type}"
    end
  end

  private

  def pairs
    @pairs ||= @alignment.aligned_pairs.order(:position)
  end

  def export_json
    {
      alignment: {
        id: @alignment.id,
        name: @alignment.name,
        lang_from: @alignment.lang_from,
        lang_to: @alignment.lang_to,
        model_info: @alignment.model_info,
        pairs_count: pairs.size,
        pairs: pairs.map do |p|
          { position: p.position, text_from: p.text_from, text_to: p.text_to, type: p.alignment_type }
        end
      }
    }.to_json
  end

  def export_txt
    pairs.map { |p| "#{p.text_from}\t#{p.text_to}" }.join("\n")
  end

  def export_tmx
    builder = Nokogiri::XML::Builder.new(encoding: "UTF-8") do |xml|
      xml.tmx(version: "1.4") do
        xml.header(
          creationtool: "alignment_api",
          segtype: "sentence",
          srclang: @alignment.lang_from,
          adminlang: @alignment.lang_from,
          datatype: "plaintext"
        )
        xml.body do
          pairs.each do |pair|
            xml.tu do
              xml.tuv(:"xml:lang" => @alignment.lang_from) { xml.seg pair.text_from }
              xml.tuv(:"xml:lang" => @alignment.lang_to) { xml.seg pair.text_to }
            end
          end
        end
      end
    end
    builder.to_xml
  end
end
