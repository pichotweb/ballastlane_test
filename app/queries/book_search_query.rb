# frozen_string_literal: true

class BookSearchQuery
  SEARCHABLE_FIELDS = %w[title author genre].freeze

  def initialize(scope, filters)
    @scope = scope
    @search_by = filters[:search_by]
    @query = filters[:query]
  end

  def call
    return @scope unless @query.present? && SEARCHABLE_FIELDS.include?(@search_by)

    case @search_by
    when "title"  then @scope.search_by_title(@query)
    when "author" then @scope.search_by_author(@query)
    when "genre"  then @scope.search_by_genre(@query)
    end
  end
end
