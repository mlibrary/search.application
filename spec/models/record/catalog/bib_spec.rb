RSpec.describe Search::Models::Record::Catalog::Bib do
  before(:each) do
    @data = nil
  end

  def author_browse_item_expectations(subject)
    expect(subject.text).to eq("text_string")
    expect(subject.url).to eq("#{S.base_url}/catalog?query=author:(\"search_string\")")
    expect(subject.browse_url).to eq("#{S.base_url}/catalog/browse/author?query=browse_string")
    expect(subject.kind).to eq("author")
  end

  subject do
    described_class.new(@data)
  end

  def create_catalog_api_record(*fields)
    create(:catalog_api_record, fields: fields)
  end

  context "#id" do
    it "has an id" do
      @data = create_catalog_api_record(:id)
      expect(subject.id).to eq(@data["id"])
    end
  end

  context "#title" do
    it "has only one transliterated and original text" do
      @data = create_catalog_api_record(:title)
      expect(subject.title.transliterated.text).to eq(@data["title"].first["transliterated"]["text"])
      expect(subject.title.original.text).to eq(@data["title"].first["original"]["text"])
    end
  end

  # These return a structure like this:
  # [
  #   {
  #     transliterated: {text:"" },
  #     original: {text: "" }
  #   }
  # ]
  [:access, :arrangement, :association, :audience, :awards, :bibliography,
    :biography_history, :chronology, :contents, :content_advice,
    :copy_specific_note, :copyright, :copyright_status_information, :created,
    :current_publication_frequency, :date_place_of_event, :distributed,
    :edition, :extended_summary, :finding_aids, :former_publication_frequency,
    :funding_information, :in_collection, :language_note,
    :location_of_originals, :manufactured, :map_scale, :media_format, :note,
    :numbering, :numbering_notes, :original_version_note, :performers,
    :physical_description, :place, :playing_time, :preferred_citation, :printer,
    :production_credits, :published, :publisher_number, :references, :related_items,
    :reproduction_note, :series, :series_statement,
    :source_of_acquisition, :source_of_description_note, :summary, :terms_of_use].each do |field|
    context "##{field}" do
      before(:each) do
        @data = create_catalog_api_record(field)
      end
      it "has transliterated and original text" do
        expect(subject.public_send(field).first.transliterated.text).to eq(@data[field.to_s].first["transliterated"]["text"])
        expect(subject.public_send(field).first.original.text).to eq(@data[field.to_s].first["original"]["text"])
        expect(subject.public_send(field).first.to_h).to eq({
          original: {text: @data[field.to_s].first["original"]["text"]},
          transliterated: {text: @data[field.to_s].first["transliterated"]["text"]}
        })
      end
      it "only has original text if transliterated and original are the same" do
        @data[field.to_s].first["transliterated"]["text"] = @data[field.to_s].first["original"]["text"]
        expect(subject.public_send(field).first.original.text).to eq(@data[field.to_s].first["original"]["text"])
        expect(subject.public_send(field).first.transliterated).to be_nil
        expect(subject.public_send(field).first.to_h).to eq({
          original: {text: @data[field.to_s].first["original"]["text"]}
        })
      end
      it "has paired? true when there is transliterated" do
        expect(subject.public_send(field).first.paired?).to eq(true)
      end
      it "has paired? false when there is no transliterated" do
        @data[field.to_s].first["transliterated"] = nil
        expect(subject.public_send(field).first.paired?).to eq(false)
        expect(subject.public_send(field).first.to_h).to eq({
          original: {text: @data[field.to_s].first["original"]["text"]}
        })
      end
    end
  end

  ["new_title", "other_titles", "preferred_title", "previous_title", "related_title"].each do |field|
    context "##{field}" do
      before(:each) do
        @data = create_catalog_api_record(field)
      end
      it "has text and search" do
        expected = {
          transliterated:
          {
            text: @data[field].first["transliterated"]["text"],
            search_string: @data[field].first["transliterated"]["search"].first["value"],
            field: @data[field].first["transliterated"]["search"].first["field"]
          },
          original:
          {
            text: @data[field].first["original"]["text"],
            search_string: @data[field].first["original"]["search"].first["value"],
            field: @data[field].first["original"]["search"].first["field"]
          }
        }
        expected_original_url = "#{S.base_url}/catalog?" + {query: "#{expected[:original][:field]}:\"#{expected[:original][:search_string]}\""}.to_query
        expected_transliterated_url = "#{S.base_url}/catalog?" + {query: "#{expected[:transliterated][:field]}:\"#{expected[:transliterated][:search_string]}\""}.to_query

        my_subject = subject.public_send(field).first
        expect(my_subject.paired?).to eq(true)
        expect(my_subject.transliterated.text).to eq(expected[:transliterated][:text])
        expect(my_subject.transliterated.url).to eq(expected_transliterated_url)

        expect(my_subject.original.text).to eq(expected[:original][:text])
        expect(my_subject.original.url).to eq(expected_original_url)
        expect(my_subject.to_h).to eq(
          {
            original: {
              text: expected[:original][:text],
              url: expected_original_url
            },
            transliterated: {
              text: expected[:transliterated][:text],
              url: expected_transliterated_url
            }
          }
        )
      end
    end
  end
  ["main_author", "contributors"].each do |field|
    context "##{field}" do
      before(:each) do
        @data = create_catalog_api_record(field)
      end
      it "has an author browse result" do
        expected = {
          transliterated:
          {
            text: @data[field].first["transliterated"]["text"],
            search_string: @data[field].first["transliterated"]["search"].first["value"],
            field: @data[field].first["transliterated"]["search"].first["field"],
            browse: @data[field].first["transliterated"]["browse"]
          },
          original:
          {
            text: @data[field].first["original"]["text"],
            search_string: @data[field].first["original"]["search"].first["value"],
            field: @data[field].first["original"]["search"].first["field"],
            browse: @data[field].first["original"]["browse"]
          }
        }
        expected_original_browse_url = "#{S.base_url}/catalog/browse/author?" + {query: expected[:original][:browse]}.to_query
        expected_original_url = "#{S.base_url}/catalog?" + {query: "#{expected[:original][:field]}:\"#{expected[:original][:search_string]}\""}.to_query
        expected_transliterated_browse_url = "#{S.base_url}/catalog/browse/author?" + {query: expected[:transliterated][:browse]}.to_query
        expected_transliterated_url = "#{S.base_url}/catalog?" + {query: "#{expected[:transliterated][:field]}:\"#{expected[:transliterated][:search_string]}\""}.to_query

        my_subject = subject.public_send(field).first
        expect(my_subject.paired?).to eq(true)
        expect(my_subject.transliterated.url).to eq(expected_transliterated_url)
        expect(my_subject.transliterated.text).to eq(expected[:transliterated][:text])
        expect(my_subject.transliterated.browse_url)
          .to eq(expected_transliterated_browse_url)
        expect(my_subject.transliterated.kind).to eq("author")

        expect(my_subject.original.url).to eq(expected_original_url)
        expect(my_subject.original.text).to eq(expected[:original][:text])
        expect(my_subject.original.browse_url)
          .to eq(expected_original_browse_url)
        expect(my_subject.original.kind).to eq("author")
        # debugger
        expect(my_subject.to_h).to eq({
          original: {
            text: expected[:original][:text],
            browse_url: expected_original_browse_url,
            url: expected_original_url,
            kind: "author"
          },
          transliterated: {
            text: expected[:transliterated][:text],
            browse_url: expected_transliterated_browse_url,
            url: expected_transliterated_url,
            kind: "author"
          }
        })
      end
      it "handles empty #{field}" do
        @data[field] = []
        expect(subject.public_send(field)).to eq([])
      end
      it "has a false paired when there is no transliterated" do
        @data[field.to_s][0]["transliterated"] = nil
        my_subject = subject.public_send(field).first
        expect(my_subject.paired?).to eq(false)
      end
    end
  end

  context "#call_number" do
    it "is an array with objects of text, url, browse_url, and kind" do
      @data = create_catalog_api_record(:call_number)
      cn = @data["call_number"][0]["text"]
      s = subject.call_number.first
      browse_url = "#{S.base_url}/catalog/browse/callnumber?#{{query: cn}.to_query}"
      expect(s.paired?).to eq(false)
      expect(s.text).to eq(cn)
      expect(s.url).to be_nil
      expect(s.browse_url).to eq(browse_url)
      expect(s.kind).to eq("call_number")
      expect(s.to_h).to eq({
        text: cn,
        browse_url: browse_url,
        kind: "call_number"
      })
    end
  end

  context "#lc_subjects" do
    it "is an array objects of text, url, browse_url, and kind" do
      @data = create_catalog_api_record(:lc_subjects)
      lc = "Birds -- Japan -- Identification"
      @data["lc_subjects"][0]["text"] = lc
      lc_norm = "Birds Japan Identification"
      expected_url = "#{S.base_url}/catalog?" + {query: "subject:\"#{lc_norm}\""}.to_query
      expected_browse_url = "#{S.base_url}/catalog/browse/subject?" + {query: lc_norm}.to_query
      s = subject.lc_subjects.first
      expect(s.paired?).to eq(false)
      expect(s.text).to eq(lc)
      expect(s.url).to eq(expected_url)
      expect(s.browse_url).to eq(expected_browse_url)
      expect(s.to_h).to eq({
        text: lc,
        url: expected_url,
        browse_url: expected_browse_url,
        kind: "subject"
      })
    end
  end
  context "#remediated_lc_subjects" do
    it "is an array objects of text, url, browse_url, and kind" do
      @data = create_catalog_api_record(:remediated_lc_subjects)
      lc = "Birds -- Japan -- Identification"
      @data["remediated_lc_subjects"][0]["text"] = lc
      lc_norm = "Birds Japan Identification"
      s = subject.remediated_lc_subjects.first
      expect(s.paired?).to eq(false)
      expect(s.text).to eq(lc)
      expect(CGI.unescape(s.url)).to eq("#{S.base_url}/catalog?query=subject:\"#{lc_norm}\"")
      expect(CGI.unescape(s.browse_url)).to eq("#{S.base_url}/catalog/browse/subject?query=#{lc_norm}")
    end
  end
  context "#format" do
    it "shows the icons for the formats in the marc" do
      @data = create_catalog_api_record
      @data["format"] = ["Book"]
      format = subject.format.first
      expect(format.paired?).to eq(false)
      expect(format.text).to eq("Book")
      expect(format.icon).to eq("book")
    end
  end

  context "#academic_discipline" do
    before(:each) do
      @data = create_catalog_api_record(:academic_discipline)
    end
    it "is an array of arrays of urls" do
      ad = subject.academic_discipline.first.disciplines.first
      expect(ad.text).to eq("Science")
      expected_url = "#{S.base_url}/catalog?" + {query: "academic_discipline:Science"}.to_query
      expect(ad.url).to eq(expected_url)
      expect(subject.academic_discipline.first.to_h.first).to eq(
        {
          text: "Science",
          url: expected_url
        }
      )
    end
    it "responds false to #paired?" do
      expect(subject.academic_discipline.first.paired?).to eq(false)
    end
  end

  [:bookplate, :gov_doc_number, :isbn, :issn, :language,
    :medium_of_performance, :oclc, :other_subjects, :new_title_issn,
    :previous_title_issn, :report_number].each do |uid|
    context "##{uid}" do
      before(:each) do
        @data = create_catalog_api_record(uid)
      end
      it "is an array of OpenStructs that respond to text" do
        expected = @data[uid.to_s].first["text"]
        expect(subject.public_send(uid)[0].text).to eq(expected)
      end
      it "does not include duplicates entries" do
        @data[uid.to_s].push({"text" => @data[uid.to_s].first["text"]})
        expect(subject.public_send(uid).count).to eq(1)
      end
      it "has false #paired? response" do
        expect(subject.public_send(uid)[0].paired?).to eq(false)
      end
    end
  end
end
