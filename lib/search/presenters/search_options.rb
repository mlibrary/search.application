module Search
  module Presenters
    class SearchOption
      def initialize(option)
        @option = option
      end

      def value
        @option["value"]
      end

      def id
        @option["id"] || value
      end

      def text
        @option["text"]
      end

      def group
        @option["group"]
      end

      def tip
        @option["tip"]
      end

      def tip_label
        group.capitalize + " Tip:"
      end
    end

    class BaseSearchOptions
      SEARCH_OPTIONS = Search::YamlErb.load_file(File.join(S.config_path, "search_options.yaml.erb")).map do |data|
        SearchOption.new(data)
      end

      def initialize(slug)
        @datastore = Search::Datastores.find(slug)
      end

      def datastore
        @datastore.slug
      end

      def options
        flat_list.chunk_while do |elt_before, elt_after|
          elt_before.group == elt_after.group
        end.to_a.map do |group|
          OpenStruct.new(
            optgroup: group.first.group,
            options: group
          )
        end
      end

      def parser
        @parser ||= MLibrarySearchParser::QueryParser.new(@datastore.search_options)
      end

      def flat_list
        # filtered options
        @datastore.search_options.map do |id|
          SEARCH_OPTIONS.find { |x| x.id == id }
        end
      end

      def default_option
        # get first option
        flat_list.first
      end

      def no_optgroups?
        options.count == 1
      end

      def optgroups?
        options.count > 1
      end
    end

    class SearchOptions
      ALL_BASE_SEARCH_OPTIONS = Search::Datastores.map do |datastore|
        BaseSearchOptions.new(datastore.slug)
      end

      PARSER_ERRORS = Search::YamlErb.load_file(File.join(S.config_path, "parser_errors.yaml.erb"))

      include Enumerable
      extend Forwardable

      def_delegators :@base_search_options, :flat_list, :default_option

      attr_reader :base_search_options

      def initialize(datastore_slug:, uri:)
        @uri = uri
        @datastore_slug = datastore_slug
        @base_search_options = ALL_BASE_SEARCH_OPTIONS.find { |x| x.datastore == @datastore_slug }
        @datastore = Search::Datastores.find(@datastore_slug)
      end

      def options
        if no_optgroups?
          base_search_options.options.first.options
        else
          base_search_options.options
        end
      end

      def each(&block)
        options.each do |group|
          block.call(group)
        end
      end

      def no_optgroups?
        base_search_options.no_optgroups? || search_only?
      end

      def show_optgroups?
        # check if more than one group
        base_search_options.optgroups? && !search_only?
      end

      def selected_attribute(value)
        (value == selected_option_value) ? "selected" : ""
      end

      def errors
        transformed.errors.map do |error|
          parser_error_text(error)
        end
      end

      def errors?
        transformed.errors?
      end

      def query_value
        if selected_option_value == default_option.value
          transformed.original_input
        else
          transformed.tokens_string
        end
      end

      def selected_option_value
        @selected_option_value ||= begin
          result = default_option.value

          return result if raw_query == ""

          # if any of the parts of the query are boolean return the default
          if transformed.descendants.any? do |node|
            [:and, :or, :not].any? do |x|
              node.node_type == x
            end
          end
            return result
          end

          # if there's only one field option, return that one
          first_node = transformed.children.first
          if first_node.node_type == :fielded
            found_option = flat_list.find { |option| option.value == first_node.field }
            result = found_option.value if found_option
          end

          result
        end
      end

      def search_only?
        @uri.path.split("/").last == "advanced"
      end

      def raw_query
        @uri.query_values&.dig("query") || ""
      end

      def transformed
        @transformed ||= @datastore.transform_query(raw_query)
      end

      private

      def parser_error_text(error)
        error_name = error.class.to_s.split("::").last&.underscore
        PARSER_ERRORS.dig(error_name, "message")
      end
    end
  end
end
