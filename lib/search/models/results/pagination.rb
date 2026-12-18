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
end
