# frozen_string_literal: true

require "csv"
require "fileutils"
require_relative "export_error"

class CsvExporter
  def initialize(directory = "output")
    @directory = directory
  end

  def export(items, filename = "items")
    FileUtils.mkdir_p(@directory)
    path = File.join(@directory, "#{filename}.csv")

    CSV.open(path, "w", encoding: "UTF-8") do |csv|
      next if items.empty?

      headers = items.first.keys
      csv << headers
      items.each { |item| csv << headers.map { |h| item[h] } }
    end

    path
  rescue SystemCallError, IOError, CSV::MalformedCSVError => e
    raise ExportError, "Failed to export CSV to #{path || @directory}: #{e.message}"
  end
end