# frozen_string_literal: true

require "time"

class Item
  attr_reader :attributes, :fetched_at

  def initialize(attributes = {}, fetched_at: Time.now)
    raise ArgumentError, "Attributes must be a Hash" unless attributes.is_a?(Hash)

    @attributes = attributes.transform_keys(&:to_sym)
    @fetched_at = fetched_at
  end

  def [](key)
    @attributes[key.to_sym]
  end

  def []=(key, value)
    @attributes[key.to_sym] = value
  end

  def to_h
    @attributes.merge(fetched_at: @fetched_at.iso8601)
  end

  def to_s
    pairs = @attributes.map { |k, v| "#{k}: #{v.inspect}" }.join(", ")
    "#<Item #{pairs}>"
  end
  alias inspect to_s

  def ==(other)
    other.is_a?(Item) && @attributes == other.attributes
  end

  def method_missing(method_name, *args, &block)
    return @attributes[method_name] if @attributes.key?(method_name) && args.empty?

    super
  end

  def respond_to_missing?(method_name, include_private = false)
    @attributes.key?(method_name) || super
  end
end