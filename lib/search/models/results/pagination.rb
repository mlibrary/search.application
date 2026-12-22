class Search::Models::Results::Pagination
  def self.offset_for(uri)
    page = (uri.query_values["page"] || 1).to_i
    (page - 1) * limit_for(uri)
  end

  def self.limit_for(uri)
    (uri.query_values["limit"] || 10).to_i
  end

  attr_reader :total, :limit, :offset
  def initialize(total:, limit:, offset:)
    @total = total
    @limit = limit
    @offset = offset
  end

  def per_page
    limit
  end

  def first_index
    offset + 1
  end

  def last_index
    [(offset + limit), total].min
  end

  def current_page
    (offset / limit) + 1
  end

  def total_pages
    # if there's a remainder of results there is a ragged last page
    ragged = total % limit != 0
    # if the last page is ragged, we need to add a page
    last_page = ragged ? 1 : 0
    (total / limit) + last_page
  end

  def has_previous_page?
    current_page > 1
  end

  def has_next_page?
    current_page < total_pages
  end

  def previous_url(uri)
    update_page_param(uri: uri, page_value: current_page - 1)
  end

  def next_url(uri)
    update_page_param(uri: uri, page_value: current_page + 1)
  end

  private

  def update_page_param(uri:, page_value:)
    result = Addressable::URI.parse(uri)
    query_values = result.query_values(Array) || []
    query_values.delete_if { |x| x[0] == "page" }
    query_values.append(["page", page_value])
    result.query_values = query_values
    result.display_uri.to_s
  end
end
