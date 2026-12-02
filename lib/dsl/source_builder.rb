# frozen_string_literal: true

class SourceBuilder
  attr_reader :config

  def initialize(url)
    @config = { url: url, fields: {} }
  end

  def timeout(seconds)        = @config[:timeout] = seconds
  def item_selector(selector) = @config[:item_selector] = selector
  def filter(&block)          = @config[:filter] = block

  def field(name, selector:, attribute: nil)
    entry = { selector: selector }
    entry[:attribute] = attribute if attribute
    @config[:fields][name.to_sym] = entry
  end
  
  def next_page_selector(selector)
    @config[:next_page_selector] = selector
  end

  def max_pages(count)
    @config[:max_pages] = count.to_i
  end
end