module Search::Presenters::Record::Databases
  class Full < Search::Presenters::Record::Base
    METADATA_METHODS = [
      :description,
      :type,
      :access_type,
      :new,
      :coverage,
      :alt_title,
      :more_information,
      :academic_discipline
    ]
    def self.datastore
      "databases"
    end

    def title
      [OpenStruct.new(text: @record.bib.title.text, css_class: "title-primary")]
    end
    # Plain content, multiple_field_display
    [
      {uid: :type, field: "Database type"},
      {uid: :access_type, field: "Access type"},
      # {uid: :permalink, field: "Permalink"},
      {uid: :coverage, field: "Coverage"},
      {uid: :alt_title, field: "Alternative Title(s)"},
      {uid: :platform, field: "Interface Platform"},
      {uid: :new, field: "New"},
      {uid: :trial, field: "Trial"}
    ].each do |f|
      define_method(f[:uid]) do
        if @record.bib.public_send(f[:uid]).present?
          field_for(
            uid: f[:uid],
            field: f[:field],
            partial: "plain_text",
            values: @record.bib.public_send(f[:uid])
          )
        end
      end
    end

    def format
      field_for(
        uid: "format",
        field: "Formats",
        partial: "format",
        values: @record.bib.format
      )
    end

    def academic_discipline
      field_for(
        uid: "academic_discipline",
        field: "Academic Discipline",
        partial: "academic_discipline",
        values: @record.bib.academic_discipline
      )
    end

    [
      {uid: :description, field: "Description"},
      {uid: :brief_description, field: "Description"}
    ].each do |f|
      define_method(f[:uid]) do
        if @record.bib.public_send(f[:uid]).present?
          text = @record.bib.public_send(f[:uid])&.first&.text
          values = if @record.bib.special_message.present?
            [
              OpenStruct.new(to_s: text, text: text, special_message: @record.bib.special_message)
            ]
          else
            [
              Search::Models::Record::Metadata::PlainItem.new(text)
            ]
          end
          field_for(
            uid: f[:uid],
            field: f[:field],
            # partial: @record.bib.special_message ? "special_message" : "plain_text",
            partial: "plain_text",
            values: values
          )

        end
      end
    end

    def more_information
      field_for(
        uid: "more_information",
        field: "More Information",
        partial: "link_to",
        values: @record.bib.more_information
      )
    end

    def holdings
      OpenStruct.new(list: [Holding.new(@record.url)])
    end
  end

  class Brief < Full
    METADATA_METHODS = [
      :brief_description,
      :type,
      :access_type,
      :new,
      :trial
    ]
    def recommended?
      @record.recommended?
    end

    def to_h
      {
        title: @record.bib.title.to_h,
        metadata: metadata.map do |f|
          f.to_h
        end,
        url: url,
        has_external_url: external_url?,
        citation: {
          ris: ris,
          csl: csl
        }
      }
    end

    def to_json
      to_h.to_json
    end
  end

  class Preview < Full
    METADATA_METHODS = [
      :format,
      :brief_description
    ]
    def holdings
      Holding.new(@record).rows.map do |row|
        link_item = row[0]
        OpenStruct.new(text: link_item.text, url: link_item.url)
      end
    end
  end

  class Holding
    include Search::Presenters::Record::Holdings

    def initialize(url)
      @url = url
    end

    def kind
      "database"
    end

    def heading
      "Availability"
    end

    def icon
      "devices"
    end

    def empty?
      count == 0
    end

    def count
      1
    end

    def table_headings
      [table_heading_for("Action"), table_heading_for("Permalink")]
    end

    def rows
      if @url
        [[link_to_cell_for(text: "Go to database", url: @url), plain_text_cell_for(@url)]]
      else
        []
      end
    end
  end
end
