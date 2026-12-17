class Search::Presenters::Page
  class Everything < self
    EXTRA_ICONS =
      ["add", "delete", "mail", "close", "chat", "format_quote", "draft",
        "link", "collections_bookmark", "devices", "keyboard_arrow_right",
        "verified",
        "location_on", "check_circle", "warning", "error", "list",
        "arrow_back_ios", "arrow_forward_ios"]

    def self.for(uri:, patron:)
      query = uri.query_values["query"]
      result_promises = Search::Datastores.main.map do |datastore|
        Concurrent::Promises.future do
          Search::Presenters::Results.preview_for(datastore: datastore.slug, query: query)
        end
      end
      specialist_future = Concurrent::Promises.future do
        Search::Models::Specialists.for_catalog(uri)
      end
      results = {}
      result_promises.each do |future|
        result = future.value
        results[result.datastore] = result
      end
      new(uri: uri, patron: patron, results: results, specialists: specialist_future.value)
    end
    DATASTORE = Search::Datastores.find("everything")
    def datastore
      DATASTORE
    end

    def page_title
      datastore.title
    end

    def styles
      super.push("datastores/results/styles.css")
    end

    def scripts
      super.push("datastores/results/scripts.js")
    end

    # do we need this?
    def query_string
      @query_string ||= datastore.checked_query_string(@uri.query_values["query"] || "")
    end

    def current_datastore
      "everything"
    end

    def description
      datastore.description
    end

    def slug
      datastore.slug
    end

    def pagination
      Search::Models::Results::Pagination.new(total: 0, limit: 0, offset: 0)
    end

    attr_reader :results, :specialists

    def initialize(uri:, patron:, results:, specialists:)
      @uri = uri
      @results = results
      @patron = patron
      @specialists = specialists
    end

    def extra_icons
      (EXTRA_ICONS + ["arrow_forward"] + results.values.map { |x| x.icons }.flatten).uniq
    end

    def show_specialists?(index)
      @specialists.count > 0 && index == 3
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
  end
end
