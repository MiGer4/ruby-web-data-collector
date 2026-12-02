# frozen_string_literal: true

require "yaml"

class ConfigError < StandardError; end

class Configurator
  REQUIRED_SECTIONS = %i[application source database output].freeze

  def initialize(path = "config/settings.yml")
    @path = path
    @config = load_file
    validate!
  end

  def application = @config[:application]
  def source = @config[:source]
  def database = @config[:database]
  def output = @config[:output]

  private

  def load_file
    raise ConfigError, "Config file not found: #{@path}" unless File.exist?(@path)

    YAML.safe_load_file(@path, symbolize_names: true)
  rescue Psych::SyntaxError => e
     raise ConfigError, "Error while loading config file #{@path}: #{e.message}"
  end

  def validate!
    raise ConfigError, "Config file is empty or invalid" unless @config.is_a?(Hash)

    REQUIRED_SECTIONS.each { |section| raise ConfigError, "Missing or invalid section: #{section}" unless @config[section].is_a?(Hash) }
  end
end