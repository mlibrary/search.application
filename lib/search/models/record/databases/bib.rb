class Search::Models::Record::Databases::Bib
  FORMAT_ICONS = YAML.load_file(File.join(S.config_path, "format_icons.yaml"))
  # map_*_field methods come from this
  include Search::Models::Record::Metadata

  def initialize(data)
    @data = data
    @datastore = "databases"
  end

  def id
    @data["id"]
  end

  def title
    map_text_field("title").first
  end

  def format
    [
      OpenStruct.new(text: "Database", icon: FORMAT_ICONS["Database"], paired?: false)
    ]
  end

  [:description, :brief_description, :special_message, :coverage, :access_type, :alt_title, :platform].each do |uid|
    define_method(uid) do
      map_text_field(uid)
    end
  end

  def type
    map_field("type") do |text|
      PlainItem.new(text)
    end
  end

  def permalink
    map_field("permalink") do |text|
      PlainItem.new(text) if text
    end
  end

  [:new, :trial].each do |uid|
    define_method(uid) do
      map_field(uid) do |item|
        PlainItem.new("Yes")
      end
    end
  end

  def more_information
    map_field("more_information") do |item|
      PlainLinkToItem.new(text: item["text"], url: item["url"])
    end
  end

  def academic_discipline
    map_field("academic_discipline") do |ad|
      AcademicDisciplineItem.new(data: ad, datastore: @datastore)
    end
  end
end
