module Search::Presenters
  module Results
    def self.preview_for(datastore:, query:)
      "Search::Presenters::Results::#{datastore.capitalize}".constantize.preview_for(query)
    end

    def self.for(datastore:, uri:)
      "Search::Presenters::Results::#{datastore.capitalize}".constantize.for(uri)
    end

    class Base
      FILTER_ORDER = []
      SORT_OPTIONS = []
      def self.preview_for(query)
        results = "Search::Models::Results::#{datastore.capitalize}".constantize.for(Addressable::URI.parse("?query=#{query}&limit=3"))
        new(results, size: "preview")
      end

      def self.datastore
        to_s.split("::").last.to_s.downcase
      end

      def self.for(uri)
        future = Concurrent::Promises.future do
          "Search::Models::Results::#{datastore.capitalize}".constantize.for(uri)
        end
        specialists = if Search::Models::Results::Pagination.offset_for(uri) == 0
          Search::Models::Specialists.send("for_#{datastore}", uri)
        else
          []
        end
        new(future.value, specialists: specialists)
      end
      attr_reader :specialists

      def initialize(results, specialists: [], size: "brief")
        @results = results
        @specialists = specialists
        @size = size
      end

      def datastore
        self.class.datastore
      end

      def pagination
        @results.pagination
      end

      def all_filters
        @all_filters ||= @results.filters.map do |filter|
          filter.values.map do |v|
            Search::Presenters::Results::Filter.for(
              uri: @results.originating_uri, uid: filter.field, value: v.value, count: v.count
            )
          end
        end
      end

      def active_filters
        all_filters.flatten.select { |x| x.active? }
      end

      def boolean_filters
        []
      end

      def records
        @records ||= @results.records.map do |record|
          "Search::Presenters::Record::#{datastore.capitalize}::#{@size.capitalize}".constantize.new(record)
        end
      end

      def icons
        records.map { |x| x.icons }.flatten.uniq
      end

      def records_count
        @records_count ||= @results.records.count
      end

      def specialists_count
        @specialists_count ||= @specialists.count
      end

      def filters
        filter_order = self.class::FILTER_ORDER
        all_filters.map do |group|
          first = group.first
          OpenStruct.new(uid: first.uid, name: first.group_name, options: group.reject { |x| x.active? })
        end.select { |x| filter_order.include?(x.uid) }.sort_by do |f|
          filter_order.index(f.uid)
        end
      end

      def show_specialists?(index)
        if pagination.offset == 0 && specialists_count > 0
          index == if records_count < 3
            records_count - 1
          else
            2
          end
        else
          false
        end
      end

      def sort_options
        self.class::SORT_OPTIONS.map do |option|
          SortOption.new(**option, uri: @results.originating_uri)
        end
      end

      class SortOption
        attr_reader :uid, :name
        def initialize(uid:, name:, uri:)
          @uid = uid
          @name = name
          @uri = uri
        end

        def selected
          # This will take the first of the sort matches
          sort_value = (@uri.query_values || {})["sort"]
          if (sort_value.nil? && uid == "relevance") || sort_value == uid
            "selected"
          else
            ""
          end
        end
      end
    end
  end
end
require_relative "results/filters"

class Search::Presenters::Results::Catalog < Search::Presenters::Results::Base
  FILTER_ORDER = [
    "availability",
    "format",
    "subject",
    "date_of_publication",
    "language",
    "location",
    "academic_discipline",
    "author",
    "place_of_publication",
    "region",
    "collection"
  ]

  SORT_OPTIONS = [
    {uid: "relevance", name: "Relevance"},
    {uid: "date_asc", name: "Published/Created Date (oldest first)"},
    {uid: "date_desc", name: "Published/Created Date (newest first)"},
    {uid: "author_asc", name: "Author (A-Z)"},
    {uid: "author_desc", name: "Author (Z-A)"},
    {uid: "date_added", name: "Date added (Newest First)"},
    {uid: "title_asc", name: "Title (A-Z)"},
    {uid: "title_desc", name: "Title (Z-A)"}
  ]

  def boolean_filters
    [
      Search::Presenters::Results::BooleanFilter.for(
        uri: @results.originating_uri, uid: "search_only", default: "false", label: "View HathiTrust search-only materials"
      )
    ]
  end
end

class Search::Presenters::Results::Onlinejournals < Search::Presenters::Results::Base
  FILTER_ORDER = [
    "subject",
    "language",
    "place_of_publication",
    "academic_discipline"
  ]

  def boolean_filters
    []
  end
end

class Search::Presenters::Results::Articles < Search::Presenters::Results::Base
  FILTER_ORDER = [
    "format",
    "subject",
    "date",
    "language"
  ]
  SORT_OPTIONS = [
    {uid: "relevance", name: "Relevance"},
    {uid: "date_asc", name: "Published/Created Date (oldest first)"},
    {uid: "date_desc", name: "Published/Created Date (newest first)"}
  ]

  def boolean_filters
    [
      {
        uid: "is_scholarly",
        default: "false",
        label: "Articles from scholarly journals only"
      },
      {
        uid: "exclude_newspapers",
        default: "false",
        label: "Exclude newspaper articles"
      },
      {
        uid: "available_online",
        default: "false",
        label: "Available online"
      },
      {
        uid: "is_open_access",
        default: "false",
        label: "Show open access only"
      },
      {
        uid: "holdings_only",
        default: "true",
        label: "U-M library materials only"
      }
    ].map do |params|
      Search::Presenters::Results::BooleanFilter.for(
        uri: @results.originating_uri, **params
      )
    end
  end
end

class Search::Presenters::Results::Databases < Search::Presenters::Results::Base
  FILTER_ORDER = [
    "academic_discipline",
    "access_type",
    "database_type"
  ]

  SORT_OPTIONS = [
    {uid: "relevance", name: "Relevance"},
    {uid: "title_asc", name: "Title (A-Z)"},
    {uid: "title_desc", name: "Title (Z-A)"}
  ]

  def boolean_filters
    []
  end
end

class Search::Presenters::Results::Guidesandmore < Search::Presenters::Results::Base
  FILTER_ORDER = [
    "type"
  ]

  SORT_OPTIONS = [
    {uid: "relevance", name: "Relevance"},
    {uid: "title_asc", name: "Title (A-Z)"},
    {uid: "title_desc", name: "Title (Z-A)"},
    {uid: "date_asc", name: "Creation Date (oldest first)"},
    {uid: "date_desc", name: "Creation Date (newest first)"}
  ]

  def boolean_filters
    []
  end
end

class Search::Presenters::Results::Everything
  def self.for(uri)
    new
  end
end
