# frozen_string_literal: true

require "json"
require "fileutils"
require_relative "export_error"

class JsonExporter
  def initialize(directory = "output")
    @directory = directory
  end

  def export(items, filename = "items")
    FileUtils.mkdir_p(@directory)
    path = File.join(@directory, "#{filename}.json")
    File.write(path, JSON.pretty_generate(items))
    path
  rescue SystemCallError, IOError, JSON::GeneratorError => e
    raise ExportError, "Failed to export JSON to #{path || @directory}: #{e.message}"
  end
end