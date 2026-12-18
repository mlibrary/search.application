module Search
  module Presenters
    module Record
      def self.for_datastore(datastore:, id:, size: "full", uri: nil)
        "Search::Presenters::Record::#{datastore.capitalize}::#{size.capitalize}".constantize.for(id, uri: uri)
      end

      def self.for_list(datastore:, data:)
        "Search::Presenters::Record::#{datastore.capitalize}::Brief".constantize.new(
          "Search::Models::Record::#{datastore.capitalize}".constantize.new(data)
        )
      end

      class Base
        METADATA_METHODS = []
        def self.datastore
          raise NotImplementedError
        end

        def self.for(id, uri: nil)
          record = "Search::Models::Record::#{datastore.capitalize}".constantize.for(id, uri: uri)
          new(record)
        end

        def initialize(record)
          @record = record
        end

        [:title, :metadata].each do |m|
          define_method m do
            raise NotImplementedError
          end
        end

        def respond_to_missing?(method, *args, **kwargs, &block)
          self.class::METADATA_METHODS.any?(method)
        end

        def method_missing(method, *args, **kwargs, &block)
          super unless respond_to_missing?(method)
          S.logger.debug("#{method} not defined in Presenters::Record::#{datastore.capitalize}::Full")
          nil
        end

        def metadata
          self.class::METADATA_METHODS.map { |field| public_send(field) }.compact
        end

        def id
          @record.bib.id
        end

        def recommended?
          false
        end

        def position
          @record.position
        end

        def url
          return base_url if @record.originating_uri.nil?
          result = Addressable::URI.parse(base_url)
          request_qv = Addressable::URI.parse(@record.originating_uri).query_values(Array) || []
          request_qv.reject! { |x| x[0] == "position" }
          request_qv.append(["position", @record.position]) unless @record.position.nil?
          result.query_values = request_qv
          result.display_uri.to_s
        end

        def ris_action_url
          "#{base_url}/ris"
        end

        def datastore
          self.class.datastore
        end

        def ris
          @record.citation.ris
        end

        def csl
          @record.citation.csl
        end

        def meta_tags
          @record.citation.meta_tags
        end

        def shelf_browse
        end

        def indexing_date
        end

        def marc_record
        end

        def icons
          []
        end

        def external_url?
          false
        end

        private

        def base_url
          "#{S.base_url}/#{datastore}/record/#{id}"
        end

        def field_for(partial:, values:, field: nil, uid: nil)
          Field.new(uid: uid, field: field, partial: partial, values: values) if values.present?
        end
      end

      class Field
        attr_reader :uid, :field, :partial, :values
        def initialize(field:, partial:, values:, uid: nil)
          @field = field
          @partial = partial
          @values = values
          @uid = uid
        end

        include Enumerable

        def each(&block)
          @values.each(&block)
        end

        def to_h
          {
            field: field,
            partial: partial,
            uid: uid,
            values: values.map { |x| x.to_h }[0, 3],
            total: values.count
          }
        end
      end
    end
  end
end

require "search/presenters/record/holdings"
require "search/presenters/record/catalog"
require "search/presenters/record/onlinejournals"
require "search/presenters/record/articles"
require "search/presenters/record/databases"
require "search/presenters/record/guidesandmore"
