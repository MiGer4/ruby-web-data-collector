# frozen_string_literal: true

require "mechanize"
require "uri"
require_relative "item"
require_relative "item_collection"

class ParserError < StandardError; end

class SimpleWebsiteParser
  def initialize(config)
    config = config.transform_keys(&:to_sym)
    raise ArgumentError, "Missing required config keys: url, item_selector, fields" unless config[:url] && config[:item_selector] && config[:fields]

    @url = config[:url]
    @item_selector = config[:item_selector]
    @fields = config[:fields]
    @max_pages = (config[:max_pages] || 1).to_i
    @next_page_selector = config[:next_page_selector]

    timeout = config[:timeout] || 10
    @agent = Mechanize.new do |agent|
      agent.open_timeout = timeout
      agent.read_timeout = timeout
    end
  end

  def parse
    collection = ItemCollection.new
    current_url = @url
    pages_parsed = 0

    while current_url && pages_parsed < @max_pages
      page = fetch_page(current_url)
      page.search(@item_selector).each do |node|
        collection.add(extract_item(node, current_url))
      end
      pages_parsed += 1

      next_link = @next_page_selector ? page.at(@next_page_selector) : nil
      current_url = next_link ? URI.join(current_url, next_link["href"]).to_s : nil
    end

    collection
  end

  private

  def fetch_page(url)
    @agent.get(url)
  rescue Mechanize::Error, SocketError, Net::OpenTimeout, Net::ReadTimeout => e
    raise ParserError, "Failed to fetch #{url}: #{e.message}"
  end

  def extract_item(node, page_url)
    attributes = { source_url: page_url }
    @fields.each { |field_name, rule| attributes[field_name] = extract_field(node, rule, page_url) }
    Item.new(attributes)
  end

  def extract_field(node, rule, page_url)
    case rule
    when String
      node.at_css(rule)&.text&.strip
    when Hash
      rule = rule.transform_keys(&:to_sym)
      element = node.at_css(rule[:selector])
      return nil unless element

      attr = rule[:attribute] || rule[:attr]
      return element.text.strip unless attr

      attr = attr.to_s
      value = element[attr]&.strip
      return nil unless value

      %w[href src].include?(attr) ? URI.join(page_url, value).to_s : value
    else
      raise ArgumentError, "Unsupported field rule: #{rule.inspect}"
    end
  end
end