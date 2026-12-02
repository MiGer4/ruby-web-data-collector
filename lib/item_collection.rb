#frozen_string_literal: true

require_relative "item"

class ItemCollection
  include Enumerable

  def initialize(items=[])
    @items=[]
    items.each { |item| add(item) }
  end

  def add(item)
    raise TypeError, "Expected Item, got #{item.class}" unless item.is_a?(Item)

    @items << item
    self
  end
  alias << add

  def each(&block)
    return enum_for(:each) unless block_given?

    @items.each(&block)
  end

  def size
    @items.size
  end
  alias length size
  alias count size

  def empty?
    @items.empty?
  end

  def find_by(attribute, value)
    @items.find { |item| item[attribute] == value }
  end

  def filter_by(&block)
    raise ArgumentError, "Block is required for filtering" unless block_given?

    self.class.new(@items.select(&block))
  end

  def sort_by_attribute(attribute, descending: false)
    sorted = @items.sort_by{ |item| item[attribute].to_s }
    sorted.reverse! if descending
    self.class.new(sorted)
  end

  def to_a_of_hashes
    @items.map(&:to_h)
  end
end