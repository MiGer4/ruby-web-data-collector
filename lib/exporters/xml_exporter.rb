# frozen_string_literal: true

require "nokogiri"
require "fileutils"
require_relative "export_error"

class XmlExporter
  def initialize(directory = "output")
    @directory = directory
  end

  def export(items, filename = "items")
    FileUtils.mkdir_p(@directory)
    path = File.join(@directory, "#{filename}.xml")

    builder = Nokogiri::XML::Builder.new(encoding: "UTF-8") do |xml|
      xml.items do
        items.each do |item|
          xml.item do
            item.each { |key, value| xml.send(key, value) }
          end
        end
      end
    end

    File.write(path, builder.to_xml)
    path
  rescue SystemCallError, IOError => e
    raise ExportError, "Failed to export XML to #{path || @directory}: #{e.message}"
  end
end