class Search::Presenters::Page
  class Results < DatastoreStatic
    EXTRA_ICONS =
      ["add", "delete", "mail", "close", "chat", "format_quote", "draft",
        "link", "collections_bookmark", "devices", "keyboard_arrow_right",
        "verified",
        "location_on", "check_circle", "warning", "error", "list",
        "arrow_back_ios", "arrow_forward_ios"]

    def self.for(slug:, uri:, patron:)
      datastore = Search::Datastores.find(slug)
      results = Search::Presenters::Results.for(datastore: slug, uri: uri)
      new(datastore: datastore, uri: uri, patron: patron, results: results)
    end

    attr_reader :uri

    def initialize(datastore:, uri:, patron:, results:)
      @description = datastore.description
      @slug = datastore.slug
      @datastore = datastore # datastore object
      @uri = uri
      @patron = patron
      @results = results
    end

    def styles
      super.push("datastores/results/styles.css")
    end

    def scripts
      super.push("datastores/results/scripts.js")
    end

    def query_string
      @query_string ||= @datastore.checked_query_string(@uri.query_values["query"] || "")
    end

    def page_title
      @datastore.title
    end

    def citation
      Search::Presenters::Actions::Action::Citation.new(entries)
    end

    def ris_action_url
    end

    def filters
      @results.filters
    end

    def active_filters
      @results.active_filters
    end

    def sort_options
      @results.sort_options
    end

    def boolean_filters
      @results.boolean_filters
    end

    def clear_filters_url
      @uri.to_s
      result = @uri.dup
      query_values = (result.query_values(Array) || [])
        .select { |qv| !qv[0].starts_with?("filter") }
      result.query_values = query_values
      result.display_uri.to_s
    end

    def browse
      Search::Presenters::Browse.new(datastore: @slug)
    end

    def pagination
      @results.pagination
    end

    def entries
      @results.records
    end

    def specialists
      @results.specialists
    end

    def show_specialists?(index)
      @results.show_specialists?(index)
    end

    def show_holdings?
      true
    end

    private

    def title_parts
      result = []
      if query_string != ""
        result.push(query_string)
      end
      result.push(page_title)
      result
    end

    def extra_icons
      (EXTRA_ICONS + ["arrow_forward"] + entries.map { |x| x.icons }.flatten).uniq
    end
  end
end
