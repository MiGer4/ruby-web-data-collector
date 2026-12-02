# frozen_string_literal: true

require_relative "source_builder"

class ConfigBuilder
  attr_reader :application

  def initialize
    @application = {}
    @source      = {}
    @database    = {}
    @output      = {}
  end

  def app(**opts)
    @application = opts
  end

  def database(**opts)
    return @database if opts.empty?

    @database = opts
  end

  def output(**opts)
    return @output if opts.empty?

    @output = opts
  end

  def source(url = nil, &block)
    return @source if url.nil?

    builder = SourceBuilder.new(url)
    builder.instance_eval(&block) if block
    @source = builder.config
  end
end