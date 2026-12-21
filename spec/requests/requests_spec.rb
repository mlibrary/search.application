RSpec.describe "requests" do
  before(:each) do
    @session = {
      email: "email",
      sms: "sms",
      logged_in: false,
      expires_at: (Time.now + 1.hour).to_i,
      campus: "aa"
    }
    @params = {
      search_datastore: "everything",
      search_option: "keyword",
      search_text: "",
      search_filters: ""
    }
  end
  let(:get_static_page) {
    env "rack.session", @session
    get "/accessibility?something=other"
  }

  def base_api_record
    create(:catalog_api_record, fields: [:id, :call_number, :title, :citation, :holdings, :indexing_date])
  end

  def base_onlinejournals_api_record
    result = base_api_record
    result["holdings"] = {"electronic_items" => [
      {
        "url" => Faker::Internet.url,
        "is_available" => true,
        "note" => Faker::Lorem.sentence,
        "description" => Faker::Lorem.sentence
      }
    ]}
    result
  end

  let(:articles_record) do
    JSON.parse(fixture("record/articles/article.json"))
  end

  let(:databases_record) do
    JSON.parse(fixture("record/databases/database.json"))
  end

  let(:guidesandmore_results) do
    JSON.parse(fixture("results/guidesandmore.json"))
  end

  def base_results
    create(:catalog_api_one_result)
  end

  def onlinejournals_results
    result = base_results
    result["records"] = [base_onlinejournals_api_record]
    result
  end

  def database_results
    result = base_results
    result["records"] = [databases_record]
    result["filters"] = []
    result
  end

  def articles_results
    result = base_results
    result["records"] = [articles_record]
    result
  end

  context "session setting" do
    context "Logged in User" do
      it "does not touch the session when unexpired" do
        @session[:logged_in] = true
        get_static_page
        expect(last_request.session[:logged_in]).to eq(true)
        expect(last_request.session[:expires_at]).not_to be_nil
      end
    end
    context "Not Logged In User" do
      it "sets the session correctly for a new user" do
        @session = {}
        get_static_page
        expect(last_request.session[:logged_in]).to eq(false)
        expect(last_request.session[:expires_at]).not_to be_nil
        expect(last_request.session[:campus]).to eq("aa")
        expect(last_request.session[:path_before_form]).to include("/accessibility?something=other")
      end
    end
  end
  context "/" do
    it "redirects to /everything" do
      get "/"
      expect(last_response.status).to eq(302)
      # TODO: this is too fuzzy a test
      expect(last_response.location).to include("everything")
    end
  end
  context "/everything" do
    it "has a title and icons" do
      get "/everything"
      expect(last_response.body).to include("Everything")
      expect(last_response.body).to include("open_in_new")
    end
  end
  context "404" do
    it "is successfull and says not found" do
      get "/this-page-does-not-exist"
      expect(last_response.status).to eq(404)
      expect(last_response.body).to include("Page not found")
    end
  end
  context "catalog search results" do
    it "shows the results page when there is a query parameter" do
      stub_request(:get, "#{S.search_api_url}/catalog/search?offset=0&query=title:(test)&limit=10&filters=library:aa&sort=relevance")
        .to_return(status: 200, body: base_results.to_json, headers: {content_type: "application/json"})
      stub_request(:get, "#{S.search_api_url}/catalog/specialists?&query=title:(test)&filters=library:aa")
        .to_return(status: 200, body: fixture("results/specialists.json"), headers: {content_type: "application/json"})
      get "/catalog?query=title:(test)&library=aa"
      expect(last_response.body).to include("Catalog results")
      expect(last_response.body).to include("So and So")
    end

    it "redirects with a library param from session campus when none included in the query" do
      get "/catalog?query=example"
      expect(last_response.location).to include("/catalog?query=example&library=aa")
    end
    it "redirects with a library param from session campus when invalid libraries included" do
      get "/catalog?query=example&library=invalid&library=also_invalid"
      expect(last_response.location).to include("/catalog?query=example&library=aa")
    end
    it "redirects with a library param from session campus (flint this time) when none included in the query" do
      @session[:campus] = "flint"
      @session[:logged_in] = true
      env "rack.session", @session
      get "/catalog?query=example"
      expect(last_response.location).to include("/catalog?query=example&library=flint")
    end
  end
  context "onlinejournals search results" do
    it "shows the results page when there is a query parameter" do
      stub_request(:get, "#{S.search_api_url}/onlinejournals/search?offset=0&query=title:(test)&limit=10&sort=relevance")
        .to_return(status: 200, body: onlinejournals_results.to_json, headers: {content_type: "application/json"})
      stub_request(:get, "#{S.search_api_url}/onlinejournals/specialists?&query=title:(test)")
        .to_return(status: 200, body: fixture("results/specialists.json"), headers: {content_type: "application/json"})
      get "/onlinejournals?query=title:(test)"
      expect(last_response.body).to include("Online Journals results")
      expect(last_response.body).to include("So and So")
      expect(last_response.body).to include("Go to online journal")
    end
  end

  context "databases search results" do
    it "shows the results page when there is a query parameter" do
      stub_request(:get, "#{S.search_api_url}/databases/search?offset=0&query=title:(test)&limit=10&sort=relevance")
        .to_return(status: 200, body: database_results.to_json, headers: {content_type: "application/json"})
      stub_request(:get, "#{S.search_api_url}/databases/specialists?&query=title:(test)")
        .to_return(status: 200, body: fixture("results/specialists.json"), headers: {content_type: "application/json"})
      get "/databases?query=title:(test)"
      expect(last_response.body).to include("Databases results")
      expect(last_response.body).to include("So and So")
      expect(last_response.body).to include("Go to database")
    end
  end

  context "post /search" do
    context "searching with `keyword` selected" do
      it "redirects to the default datastore landing page" do
        get_static_page
        post "/search", @params
        expect(last_response.location).to end_with("/everything")
      end
    end
    context "searching with a different option selected" do
      it "redirects to `search.lib.umich.edu` with the query wrapped" do
        search_option = "title"
        post "/search", @params.merge(search_option: search_option, search_datastore: "catalog", search_text: "something")
        location = last_response.location
        uri = Addressable::URI.parse(location)
        query_params = URI.decode_www_form(uri.query).to_h
        expect(query_params["query"]).to start_with("#{search_option}:(")
        expect(query_params["query"]).to end_with(")")
      end
    end
    context "posting a search to the same datastore" do
      it "retains the existing filters when searching the same datastore" do
        post "/search", {search_option: "keyword", search_datastore: "catalog", search_text: "something", search_filters: "library=aa&filters.availability=Physical"}
        uri = Addressable::URI.parse(last_response.location)
        expect(uri.query_hash["filters.availability"]).to eq("Physical")
      end
    end
  end
  context "/articles" do
    before(:each) do
      @session = {
        email: nil,
        logged_in: false,
        expires_at: (Time.now + 1.hour).to_i,
        campus: "flint"
      }
    end
    context "flint messages" do
      it "shows the flint message for someone with a flint campus" do
        env "rack.session", @session
        get "/articles"
        expect(last_response.body).to match(/For the best results/)
      end
      it "does not show the message for someone not with flint campus" do
        @session[:campus] = nil
        env "rack.session", @session
        get "/articles"
        expect(last_response.body).not_to match(/For the best results/)
      end
    end
    context "search" do
      it "shows the results page when there is a query parameter" do
        stub_request(:get, "#{S.search_api_url}/articles/search?offset=0&query=title:(test)&limit=10&sort=relevance")
          .to_return(status: 200, body: articles_results.to_json, headers: {content_type: "application/json"})
        stub_request(:get, "#{S.search_api_url}/catalog/specialists?&query=title:(test)")
          .to_return(status: 200, body: fixture("results/specialists.json"), headers: {content_type: "application/json"})
        get "/articles?query=title:(test)"
        expect(last_response.body).to include("Articles results")
        expect(last_response.body).to include("So and So")
        expect(last_response.body).to include("Full text")
      end
    end
    context "/articles/record/:id" do
      it "shows the article record page" do
        bib_id = articles_record["id"]
        stub_request(:get, "#{S.search_api_url}/articles/records/#{bib_id}")
          .to_return(status: 200, body: articles_record.to_json, headers: {content_type: "application/json"})
        get "/articles/record/#{bib_id}"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include(articles_record["title"][0]["text"])
        expect(last_response.body).to include("/articles/record/#{bib_id}/ris")
        expect(last_response.body).to include("Go to item")
      end
    end
  end
  context "/guidesandmore" do
    context "search" do
      it "shows the results page when there is a query parameter" do
        stub_request(:get, "#{S.search_api_url}/guidesandmore/search?offset=0&query=title:(test)&limit=10&sort=relevance")
          .to_return(status: 200, body: guidesandmore_results.to_json, headers: {content_type: "application/json"})
        stub_request(:get, "#{S.search_api_url}/catalog/specialists?&query=title:(test)")
          .to_return(status: 200, body: fixture("results/specialists.json"), headers: {content_type: "application/json"})
        get "/guidesandmore?query=title:(test)"
        expect(last_response.body).to include("Guides and More results")
        expect(last_response.body).to include("So and So")
        expect(last_response.body).to include("Christmas music")
      end
    end
    context "brief" do
      it "shows a brief record" do
        record = guidesandmore_results["records"][0]
        id = record["id"]
        stub_request(:get, "#{S.search_api_url}/guidesandmore/records/#{id}")
          .to_return(status: 200, body: record.to_json, headers: {content_type: "application/json"})
        get "/guidesandmore/record/#{id}/brief"
        expect(last_response.status).to eq(200)
        expect(last_response.body).to include("Christmas music")
        expect(last_response.content_type).to eq("application/json")
      end
    end
  end
  context "/catalog/record/:id" do
    it "shows the catalog record page" do
      data = base_api_record
      bib_id = data["id"]
      call_number = data["call_number"][0]["text"]
      stub_request(:get, "#{S.search_api_url}/catalog/records/#{bib_id}")
        .to_return(status: 200, body: data.to_json, headers: {content_type: "application/json"})
      stub_request(:get, "#{S.catalog_browse_url}/carousel?query=#{call_number}")
        .to_return(status: 200, body: [], headers: {})
      get "/catalog/record/#{bib_id}"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include(data["title"][0]["original"]["text"])
      expect(last_response.body).to include("/catalog/record/#{bib_id}/ris")
    end
  end
  context "/onlinejournals/record/:id" do
    it "shows the catalog record page" do
      data = base_onlinejournals_api_record
      bib_id = data["id"]
      stub_request(:get, "#{S.search_api_url}/onlinejournals/records/#{bib_id}")
        .to_return(status: 200, body: data.to_json, headers: {content_type: "application/json"})
      get "/onlinejournals/record/#{bib_id}"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include(data["title"][0]["original"]["text"])
      expect(last_response.body).to include("/onlinejournals/record/#{bib_id}/ris")
      expect(last_response.body).to include("Go to online journal")
    end
  end

  context "/databases/record/:id" do
    it "shows the databases record page" do
      id = databases_record["id"]
      stub_request(:get, "#{S.search_api_url}/databases/records/#{id}")
        .to_return(status: 200, body: databases_record.to_json, headers: {content_type: "application/json"})
      get "/databases/record/#{id}"
      expect(last_response.status).to eq(200)
      expect(last_response.body).to include(databases_record["title"][0]["text"])
      expect(last_response.body).to include("/databases/record/#{id}/ris")
      expect(last_response.body).to include("Go to database")
    end
  end

  context "/catalog/record/:bib_id/ris" do
    it "returns an ris file" do
      citation = {
        "citation" => {
          "tagged" => [
            {
              "content" => "MUSIC",
              "ris" => [
                "TY"
              ],
              "meta" => []
            },
            {
              "content" => "Some Author Name",
              "ris" => [
                "AU"
              ],
              "meta" => ["author"]
            },
            {
              "content" => "",
              "ris" => [
                "ER"
              ],
              "meta" => []
            }
          ],
          "csl" => {
            "id" => "99mms_id",
            "type" => "book",
            "title" => "The title of the book"
          }
        }
      }
      data = base_api_record
      bib_id = data["id"]
      data["citation"] = citation["citation"]
      stub_request(:get, "#{S.search_api_url}/catalog/records/#{bib_id}")
        .to_return(status: 200, body: data.to_json, headers: {content_type: "application/json"})
      get "/catalog/record/#{bib_id}/ris"
      expect(last_response.headers["Content-Type"]).to eq("application/x-research-info-systems")
      expect(last_response.headers["Content-Disposition"]).to include("#{bib_id}.ris")
    end
    it "redirects to past activity when there is network timeout" do
      bib_id = "9912345"
      stub_request(:get, "#{S.search_api_url}/catalog/records/#{bib_id}")
        .to_timeout
      get "/catalog/record/#{bib_id}/ris"
      expect(last_response.status).to eq(302)
    end
  end

  context "/everything" do
    context "/list" do
      it "loads the page" do
        get "/everything/list"
        expect(last_response.body).to include("My Temporary List")
        expect(last_response.status).to eq(200)
      end
    end
  end
end
