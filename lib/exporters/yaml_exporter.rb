# frozen_string_literal: true

require "yaml"
require "fileutils"
require_relative "export_error"

class YamlExporter
  def initialize(directory = "output")
    @directory = directory
  end

  def export(items, filename = "items")
    FileUtils.mkdir_p(@directory)
    path = File.join(@directory, "#{filename}.yml")
    data = items.map { |item| item.transform_keys(&:to_s) }

    File.write(path, data.to_yaml)
    path
  rescue SystemCallError, IOError => e
    raise ExportError, "Failed to export YAML to #{path || @directory}: #{e.message}"
  end
end