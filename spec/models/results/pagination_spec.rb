RSpec.describe Search::Models::Results::Pagination do
  let(:params) { {total: 50, limit: 10, offset: 0} }
  def generate_uri(page: nil, limit: nil)
    uri_str = "/catalog?query=whatever"
    uri_str += "&page=#{page}" if page
    uri_str += "&limit=#{limit}" if limit
    Addressable::URI.parse(uri_str)
  end
  context ".offset_for" do
    it "handles page 1, limit 1" do
      subj = described_class.offset_for(generate_uri(page: 1, limit: 1))
      expect(subj).to eq(0)
    end
    it "handles page 2, limit 1" do
      subj = described_class.offset_for(generate_uri(page: 2, limit: 1))
      expect(subj).to eq(1)
    end
    it "handles page 2, limit 10" do
      subj = described_class.offset_for(generate_uri(page: 2, limit: 10))
      expect(subj).to eq(10)
    end
    it "handles no page no limit" do
      subj = described_class.offset_for(generate_uri)
      expect(subj).to eq(0)
    end
    it "handles page without limit" do
      subj = described_class.offset_for(generate_uri(page: 3))
      expect(subj).to eq(20)
    end
    it "handles limit without page" do
      subj = described_class.offset_for(generate_uri(limit: 1))
      expect(subj).to eq(0)
    end
  end
  subject do
    described_class.new(**params)
  end

  context "#total" do
    it "returns the total" do
      expect(subject.total).to eq(50)
    end
  end

  context "#limit / per_page" do
    it "returns the limit" do
      expect(subject.limit).to eq(10)
    end

    it "returns limit for per page" do
      expect(subject.per_page).to eq(10)
    end
  end

  context "#first_index" do
    it "handles a page 1" do
      expect(subject.first_index).to eq(1)
    end
    it "handles page 2" do
      params[:offset] = 10
      expect(subject.first_index).to eq(11)
    end
    it "handles page 3 with different limit" do
      params[:limit] = 5
      params[:offset] = 10
      expect(subject.first_index).to eq(11)
    end
  end
  context "#last_index" do
    it "handles a page 1" do
      expect(subject.last_index).to eq(10)
    end
    it "handles page 2" do
      params[:offset] = 10
      expect(subject.last_index).to eq(20)
    end
    it "handles page 3 with different limit" do
      params[:limit] = 5
      params[:offset] = 10
      expect(subject.last_index).to eq(15)
    end

    it "handles a last page" do
      params[:total] = 13
      params[:offset] = 10
      expect(subject.last_index).to eq(13)
    end
  end
  context "#current_page" do
    it "handles a page 1" do
      expect(subject.current_page).to eq(1)
    end
    it "handles a page 2" do
      params[:offset] = 10
      expect(subject.current_page).to eq(2)
    end
    it "handles a page 3" do
      params[:offset] = 20
      expect(subject.current_page).to eq(3)
    end
    it "handles a page 2 with different limit" do
      params[:offset] = 5
      params[:limit] = 5
      expect(subject.current_page).to eq(2)
    end
  end
  context "#total_pages" do
    it "handles 5 pages" do
      expect(subject.total_pages).to eq(5)
    end
    it "handles 1 page" do
      params[:total] = 9
      expect(subject.total_pages).to eq(1)
    end
    it "ragged last page" do
      params[:limit] = 6
      expect(subject.total_pages).to eq(9)
    end
  end
  context "#previous_url" do
    it "returns the given url with the current page decreased by 1" do
      subject_url = subject.previous_url(Addressable::URI.parse("#{S.base_url}/catalog?query=whatever"))
      subject_uri = Addressable::URI.parse(subject_url)
      expect(subject_uri.query_values["page"]).to eq("0")
      expect(subject_uri.query_values["query"]).to eq("whatever")
    end
    it "returns only one page param with the decreased page number" do
      params[:offset] = 11
      subject_url = subject.previous_url(Addressable::URI.parse("#{S.base_url}/catalog?query=whatever&page=2"))
      subject_uri = Addressable::URI.parse(subject_url)
      expect(subject_uri.query_values["page"]).to eq("1")
      expect(subject_uri.query_values["query"]).to eq("whatever")
      expect(subject_uri.query_values(Array).count { |x| x[0] == "page" }).to eq(1)
    end
  end

  context "#has_previous_page?" do
    it "is false when current page is equal to 1" do
      expect(subject.has_previous_page?).to eq(false)
    end
    it "is true when current page is greater than 1" do
      params[:offset] = 11
      expect(subject.has_previous_page?).to eq(true)
    end
  end

  context "#has_next_page?" do
    it "is true when current page is less than total pages" do
      expect(subject.has_next_page?).to eq(true)
    end

    it "is false when current_page is equal to total pages" do
      params[:offset] = 49
      expect(subject.has_next_page?).to eq(false)
    end
  end

  context "#next_url" do
    it "returns the given url with the current page decreased by 1" do
      subject_url = subject.next_url(Addressable::URI.parse("#{S.base_url}/catalog?query=whatever"))
      subject_uri = Addressable::URI.parse(subject_url)
      expect(subject_uri.query_values["page"]).to eq("2")
      expect(subject_uri.query_values["query"]).to eq("whatever")
    end
    it "returns only one page param with the decreased page number" do
      params[:offset] = 11
      subject_url = subject.next_url(Addressable::URI.parse("#{S.base_url}/catalog?query=whatever&page=2"))
      subject_uri = Addressable::URI.parse(subject_url)
      expect(subject_uri.query_values["page"]).to eq("3")
      expect(subject_uri.query_values["query"]).to eq("whatever")
      expect(subject_uri.query_values(Array).count { |x| x[0] == "page" }).to eq(1)
    end
  end
end
