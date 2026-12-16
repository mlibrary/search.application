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

    def flint_message(campus:, page_param:)
      fetch_string("flint_message") if campus == "flint" && (page_param.to_i <= 1)
    end

    def aria_current_attribute(presenter_slug)
      (slug == presenter_slug) ? "page" : "false"
    end

    def transform_query(query_string)
      builder.build(query_string)
    end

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

      def find(slug)
        all.find { |x| x.slug == slug }
      end

      def default
        find("everything")
      end
    end
  end
end
