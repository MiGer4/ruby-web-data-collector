# frozen_string_literal: true

require_relative "export_error"
require_relative "json_exporter"
require_relative "csv_exporter"
require_relative "yaml_exporter"
require_relative "xml_exporter"
require_relative "txt_exporter"

class ExporterFactory
  def self.build_all(config)
    config = config.transform_keys(&:to_sym)
    directory = config[:directory] || "output"
    formats = Array(config[:formats] || config[:format])

    raise ExportError, "No export formats specified" if formats.empty?

    formats.map { |format| build_one(format, directory) }
  end

  def self.build_one(format, directory)
    case format.to_s.downcase
    when "json"        then JsonExporter.new(directory)
    when "csv"         then CsvExporter.new(directory)
    when "yaml", "yml" then YamlExporter.new(directory)
    when "xml"         then XmlExporter.new(directory)
    when "txt"         then TxtExporter.new(directory)
    else
      raise ExportError, "Unsupported export format: #{format}"
    end
  end
end