describe Search::Models::Record::Metadata::SearchLinkToItem do
  context "#url" do
    let(:data) do
      {
        "text" => "Saeki, Akimitsu.",
        "search" => [
          {
            "field" => "author",
            "value" => "Saeki, Akimitsu."
          },
          {
            "field" => "author",
            "value" => "So and So"
          }
        ]
      }
    end
    it "combines search terms with AND" do
      subject = Search::Models::Record::Metadata::SearchLinkToItem.new(data: data, datastore: "catalog")
      uri = "#{S.base_url}/catalog?query=#{CGI.escape('author:"Saeki, Akimitsu." AND author:"So and So"')}"
      expect(subject.url).to eq(uri)
    end
    it "removes quotes within the value" do
      data["search"][1]["value"] = '"So" and "So"'
      subject = Search::Models::Record::Metadata::SearchLinkToItem.new(data: data, datastore: "catalog")
      uri = "#{S.base_url}/catalog?query=#{CGI.escape('author:"Saeki, Akimitsu." AND author:"So and So"')}"
      expect(subject.url).to eq(uri)
    end
  end
end
