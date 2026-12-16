module Search
  module Presenters
    module Record
      module Catalog
      end
    end
  end
end

require_relative "catalog/holdings"
require_relative "catalog/shelf_browse"

module Search
  module Presenters
    module Record
      module Catalog
        class Full < Search::Presenters::Record::Base
          METADATA_METHODS = [
            :format, # 00-catalog mirlyn_format
            :main_author,
            :preferred_title,
            :related_title,
            :other_titles,
            :new_title,
            :new_title_issn,
            :previous_title,
            :previous_title_issn,
            :contributors,
            :published,
            :created,
            :distributed,
            :manufactured,
            :edition,
            :series,
            :series_statement,
            :biography_history,
            :summary, # 00-catalog mirlyn summary
            :in_collection,
            :access, # 00-catalog marc_access
            :finding_aids,
            :terms_of_use,
            :language,
            :language_note,
            :performers,
            :date_place_of_event,
            :medium_of_performance,
            :preferred_citation,
            :location_of_originals,
            :funding_information,
            :source_of_acquisition,
            :related_items,
            :numbering,
            :current_publication_frequency,
            :former_publication_frequency,
            :numbering_notes,
            :source_of_description_note,
            :copy_specific_note,
            :references,
            :copyright_status_information,
            :note,
            :arrangement,
            :copyright,
            :physical_description,
            :map_scale,
            :reproduction_note,
            :original_version_note,
            :playing_time,
            :media_format,
            :audience,
            :content_advice,
            :awards,
            :production_credits,
            :bibliography,
            :isbn,
            :issn, # 00-catalog marc_issn
            :call_number, # 00-catalog callnumber_browse
            :oclc,
            :gov_doc_number,
            :publisher_number,
            :report_number,
            :chronology,
            :place,
            :printer,
            :association,
            :lc_subjects,
            :remediated_lc_subjects,
            :other_subjects,
            :academic_discipline,
            :contents, # 00-catalog contents_listing
            :bookplate,
            :extended_summary
          ]

          LINK_TO_METHODS = [
            {uid: :new_title, field: "New Title"},
            {uid: :other_titles, field: "Other Titles"},
            {uid: :preferred_title, field: "Preferred Title"},
            {uid: :previous_title, field: "Previous Title"},
            {uid: :related_title, field: "Related Title"}
          ]

          def self.datastore
            "catalog"
          end

          # Onlinejournals and Databases can sometimes be recommended, which
          # means they get a special badge in the view. Default should be no
          # badge, thus recommended? false.
          def recommended?
            false
          end

          def position
            @record.position
          end

          def title
            result = [
              OpenStruct.new(text: @record.bib.title.original.text, css_class: "title-primary")
            ]
            if @record.bib.title.paired?
              result.push OpenStruct.new(text: @record.bib.title.transliterated.text, css_class: "title-secondary")
            end
            result
          end

          def icons
            @record.bib.format.map do |f|
              f.icon
            end
          end

          def holdings
            Holdings.new(@record)
          end

          def shelf_browse
            @shelf_browse ||= begin
              result = nil
              Yabeda.shelf_browse_api_duration.measure do
                result = ShelfBrowse.for(call_number: @record.bib.call_number&.first&.text)
              end
              result
            end
          end

          def indexing_date
            @record.indexing_date.strftime("%B %-d, %Y")
          end

          def marc_record
            @record.marc
          end

          def format
            field_for(
              uid: "format",
              field: "Formats",
              partial: "format",
              values: @record.bib.format
            )
          end

          [
            {uid: :main_author, field: "Author/Creator"},
            {uid: :contributors, field: "Contributors"}
          ].each do |f|
            define_method(f[:uid]) do
              if @record.bib.public_send(f[:uid]).present?
                field_for(
                  uid: f[:uid],
                  field: f[:field],
                  partial: "browse",
                  values: @record.bib.public_send(f[:uid])
                )
              end
            end
          end

          [
            {uid: :call_number, field: "Call Number"},
            {uid: :lc_subjects, field: "Subjects (LCSH)"},
            {uid: :remediated_lc_subjects, field: "Subjects (Local)"}
          ].each do |f|
            define_method(f[:uid]) do
              if @record.bib.public_send(f[:uid]).present?
                field_for(
                  uid: f[:uid],
                  field: f[:field],
                  partial: "browse",
                  values: @record.bib.public_send(f[:uid])
                )
              end
            end
          end

          [
            {uid: :new_title, field: "New Title"},
            {uid: :other_titles, field: "Other Titles"},
            {uid: :preferred_title, field: "Preferred Title"},
            {uid: :previous_title, field: "Previous Title"},
            {uid: :related_title, field: "Related Title"}
          ].each do |f|
            define_method(f[:uid]) do
              if @record.bib.public_send(f[:uid]).present?
                field_for(
                  uid: f[:uid],
                  field: f[:field],
                  partial: "link_to",
                  values: @record.bib.public_send(f[:uid])
                )
              end
            end
          end

          # Parallel Plain text content
          [
            {uid: :access, field: "Access"},
            {uid: :arrangement, field: "Arrangement"},
            {uid: :edition, field: "Edition"},
            {uid: :association, field: "Association"},
            {uid: :audience, field: "Audience"},
            {uid: :awards, field: "Awards"},
            {uid: :bibliography, field: "Bibliography"},
            {uid: :biography_history, field: "Biography/History"},
            {uid: :chronology, field: "Chronology"},
            {uid: :content_advice, field: "Content advice"},
            {uid: :copy_specific_note, field: "Copy Specific Note"},
            {uid: :copyright, field: "Copyright"},
            {uid: :copyright_status_information, field: "Copyright status information"},
            {uid: :created, field: "Created"},
            {uid: :current_publication_frequency, field: "Current Publication Frequency"},
            {uid: :date_place_of_event, field: "Date/Place of Event"},
            {uid: :distributed, field: "Distributed"},
            {uid: :extended_summary, field: "Expanded Summary"},
            {uid: :finding_aids, field: "Indexes/Finding Aids"},
            {uid: :former_publication_frequency, field: "Former Publication Frequency"},
            {uid: :funding_information, field: "Funding Information"},
            {uid: :in_collection, field: "In Collection"},
            {uid: :language_note, field: "Language note"},
            {uid: :location_of_originals, field: "Location of Originals"},
            {uid: :manufactured, field: "Manufactured"},
            {uid: :map_scale, field: "Map Scale"},
            {uid: :media_format, field: "Media Format"},
            {uid: :note, field: "Note"},
            {uid: :numbering, field: "Numbering"},
            {uid: :numbering_notes, field: "Numbering Note"},
            {uid: :original_version_note, field: "Original version note"},
            {uid: :performers, field: "Performers"},
            {uid: :physical_description, field: "Physical Description"},
            {uid: :place, field: "Place"},
            {uid: :playing_time, field: "Playing Time"},
            {uid: :preferred_citation, field: "Preferred Citation"},
            {uid: :printer, field: "Printer"},
            {uid: :production_credits, field: "Production Credits"},
            {uid: :published, field: "Published/Created"},
            {uid: :publisher_number, field: "Publisher Number"},
            {uid: :references, field: "References"},
            {uid: :related_items, field: "Related Items"},
            {uid: :reproduction_note, field: "Reproduction note"},
            {uid: :series, field: "Series (transcribed)"},
            {uid: :series_statement, field: "Series Statement"},
            {uid: :source_of_acquisition, field: "Source of Acquisition"},
            {uid: :source_of_description_note, field: "Source of Description Note"},
            {uid: :summary, field: "Summary"},
            {uid: :terms_of_use, field: "Terms of Use"}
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

          # Plain content, single field display
          [
            {uid: :contents, field: "Contents"},
            {uid: :gov_doc_number, field: "Government Document Number"},
            {uid: :report_number, field: "Report Number"}
          ].each do |f|
            define_method(f[:uid]) do
              if @record.bib.public_send(f[:uid]).present?
                field_for(
                  uid: f[:uid],
                  field: f[:field],
                  partial: "plain_text",
                  values: @record.bib.public_send(f[:uid]).slice(0, 1)
                )
              end
            end
          end

          # Plain content, multiple field display
          [
            {uid: :bookplate, field: "Donor Information"},
            {uid: :isbn, field: "ISBN"},
            {uid: :issn, field: "ISSN"},
            {uid: :language, field: "Language"},
            {uid: :medium_of_performance, field: "Medium of Performance"},
            {uid: :new_title_issn, field: "New Title ISSN"},
            {uid: :previous_title_issn, field: "Previous Title ISSN"},
            {uid: :oclc, field: "OCLC Number"},
            {uid: :other_subjects, field: "Subjects (Other)"}
          ].each do |f|
            define_method(f[:uid]) do
              field_for(field: f[:field],
                uid: f[:uid],
                partial: "plain_text",
                values: @record.bib.public_send(f[:uid]))
            end
          end

          def academic_discipline
            field_for(
              uid: "academic_discipline",
              field: "Academic Discipline",
              partial: "academic_discipline",
              values: @record.bib.academic_discipline
            )
          end

          def preview_main_author
            field_for(
              uid: "main_author",
              partial: "link_to",
              values: @record.bib.main_author
            )
          end

          def meta_tags
            @record.citation.meta_tags
          end
        end

        class Brief < Full
          METADATA_METHODS = [
            :main_author,
            :published,
            :series
          ]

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

          private

          def holding
            if holdings.physical.count == 1
              holdings.physical.first.holding
            end
          end
        end

        class Preview < Full
          METADATA_METHODS = [
            # need to add availability
            :format, # not included in api results output at the moment
            :preview_main_author,
            :published
          ]
        end
      end
    end
  end
end

require_relative "catalog/email"
