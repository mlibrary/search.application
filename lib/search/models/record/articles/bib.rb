class Search::Models::Record::Articles::Bib
  FORMAT_ICONS = YAML.load_file(File.join(S.config_path, "format_icons.yaml"))
  # map_*_field methods come from this
  include Search::Models::Record::Metadata

  def initialize(data)
    @data = data
    @datastore = "articles"
  end

  [:id, :peer_reviewed, :retraction_notice_url].each do |uid|
    define_method(uid) do
      @data[uid.to_s]
    end
  end

  def title
    map_text_field("title").first
  end

  def format
    map_field("format") do |f|
      OpenStruct.new(text: f, icon: FORMAT_ICONS[f], paired?: false)
    end
  end

  def author
    map_field("author") do |item|
      SearchLinkToItem.new(data: item, datastore: @datastore)
    end
  end

  def subject
    map_field("subject") do |item|
      ArticlesSubjectItem.new(item)
    end
  end

  [
    :abstract, :journal_title, :issue, :volume, :pages, :publication_date, :publisher, :genre, :issn, :eissn,
    :isbn, :eisbn, :doi, :oclc, :pmid, :language, :edition
  ].each do |uid|
    define_method(uid) { map_text_field(uid.to_s) }
  end
end
