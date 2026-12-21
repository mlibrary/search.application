module Search
  class Datastore
    TRANSFORMER = MLibrarySearchParser::QueryTransformer.new
    def initialize(datastore)
      @datastore = datastore
    end

    ["slug", "title", "description"].each do |method|
      define_method(method) do
        fetch_string(method)
      end
    end

    def search_options
      @datastore["search_options"]
    end

    # Show the flint message when the campus is flint and the page is 0
    #
    # @param campus [String] The user's campus. Will be either flint or aa
    # @param page_param [String | Int | nil] The page the user is on. String of an integer is fine.
    # @return [String | nil ]
    def flint_message(campus:, page_param:)
      fetch_string("flint_message") if campus == "flint" && (page_param.to_i <= 1)
    end

    # If the datastore slug matches this datastore return "page" otherwise "false"
    #
    # @param presenter_slug [String] datastore string
    # @return [String]
    def aria_current_attribute(presenter_slug)
      (slug == presenter_slug) ? "page" : "false"
    end

    # @param query_string [String] value in the "query" param of the url params
    # @return [MLibrarySearchParser::Search]
    def transform_query(query_string)
      builder.build(query_string)
    end

    # Checks if the query string has any errors. If it does it returns a valid
    # version of the query string to search. If it is error free it returns
    # the original query string.
    #
    # @param query_string [String] value in the "query" param of the url params
    # @return [String] valid query string
    def checked_query_string(query_string)
      result = transform_query(query_string)
      if result.errors?
        result.clean_string
      else
        result.original_input
      end
    end

    def to_s
      slug.to_s
    end

    private

    def fetch_string(key)
      @datastore[key].tr("\n", " ").strip
    end

    def parser
      @parser ||= MLibrarySearchParser::QueryParser.new(search_options)
    end

    def builder
      @builder ||= MLibrarySearchParser::SearchBuilder.new({"search_fields" => search_options.map { |x| [x, nil] }.to_h})
    end

    def search_handler
      @search_handler ||= MLibrarySearchParser::SearchHandler.new
    end
  end

  module Datastores
    DATASTORES = Search::YamlErb.load_file(File.join(S.config_path, "datastores.yaml.erb")).map do |data|
      Datastore.new(data)
    end

    MAIN_DATASTORES = DATASTORES.reject { |x| x.slug == "everything" }

    class << self
      include Enumerable

      def main
        MAIN_DATASTORES
      end

      def all
        DATASTORES
      end

      def each(&block)
        all.each do |datastore|
          block.call(datastore)
        end
      end

      # @param slug [String]
      # @return [ Datastore | nil] returns a matching Datastore object
      def find(slug)
        all.find { |x| x.slug == slug }
      end

      # @return [ Datastore ] returns the "everything" Datastore object
      def default
        find("everything")
      end
    end
  end
end
