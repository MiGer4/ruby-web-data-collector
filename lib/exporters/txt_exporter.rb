# frozen_string_literal: true

require "fileutils"
require_relative "export_error"

class TxtExporter
  def initialize(directory = "output")
    @directory = directory
  end

  def export(items, filename = "items")
    FileUtils.mkdir_p(@directory)
    path = File.join(@directory, "#{filename}.txt")

    content = items.each_with_index.map do |item, index|
      lines = item.map { |key, value| "  #{key}: #{value}" }.join("\n")
      "Item ##{index + 1}\n#{lines}"
    end.join("\n\n")

    File.write(path, content)
    path
  rescue SystemCallError, IOError => e
    raise ExportError, "Failed to export TXT to #{path || @directory}: #{e.message}"
  end
end