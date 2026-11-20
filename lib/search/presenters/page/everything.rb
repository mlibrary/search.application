class Search::Presenters::Page
  class Everything < self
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
      new(uri: uri, patron: patron, results: result_promises.map { |future| future.value }, specialists: specialist_future.value)
    end
    DATASTORE = Search::Datastores.find("everything")
    def datastore
      DATASTORE
    end

    def current_datastore
      @datastore
    end

    def description
      datastore.description
    end

    def slug
      datastore.slug
    end

    def title
      datastore.title
    end

    attr_reader :results, :specialists

    def initialize(uri:, patron:, results:, specialists:)
      @uri = uri
      @results = results
      @patron = patron
      @specialists = specialists
    end
  end
end
