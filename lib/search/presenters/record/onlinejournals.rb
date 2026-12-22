require_relative "catalog"

module Search
  module Presenters
    module Record
      module Onlinejournals
        CATALOG_PRESENTER = Search::Presenters::Record::Catalog
        class Full < CATALOG_PRESENTER::Full
          def self.datastore
            "onlinejournals"
          end

          def url
            "#{S.base_url}/onlinejournals/record/#{id}"
          end

          def shelf_browse
            nil
          end

          def holdings
            Holdings.new(@record)
          end
        end

        class Brief < CATALOG_PRESENTER::Brief
          METADATA_METHODS = [
            :contributors,
            :published,
            :summary
          ]

          def recommended?
            @record.recommended?
          end

          def datastore
            "onlinejournals"
          end

          def holdings
            Holdings.new(@record)
          end
        end

        class Preview < Full
          METADATA_METHODS = [
            :format,
            :preview_main_author
          ]
          def holdings
            Holdings.new(@record).list[0].rows[0, 1].map do |row|
              link_item = row[0]
              OpenStruct.new(text: link_item.text, url: link_item.url)
            end
          end
        end
      end
    end
  end
end
require_relative "onlinejournals/holdings"
require_relative "onlinejournals/email"
