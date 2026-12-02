# frozen_string_literal: true

require_relative "configurator"
require_relative "logger_manager"
require_relative "simple_website_parser"
require_relative "database_connector"
require_relative "exporters/exporter_factory"

class Engine
  def initialize(config = "config/settings.yml", overrides = {})
    @config = config.is_a?(String) ? Configurator.new(config) : config
    @config.output[:formats] = overrides[:formats] if overrides[:formats]
    @logger = LoggerManager.new(@config.application)
  end

  def run
    db = nil
    @logger.info("Engine started")
    @logger.debug("Source config: url=#{@config.source[:url]}, selector=#{@config.source[:item_selector]}, timeout=#{@config.source[:timeout]}")

    parser = SimpleWebsiteParser.new(@config.source)
    collection = parser.parse
    @logger.info("Parsed #{collection.count} items from #{@config.source[:url]}")

    if @config.source[:filter]
      before_count = collection.count
      collection = collection.filter_by(&@config.source[:filter])
      @logger.info("Filtered items: #{collection.count} kept out of #{before_count}")
    end

    if collection.count.zero?
      @logger.warn("No items parsed — check item_selector in settings.yml")
    else
      @logger.debug("Sample item: #{collection.first.to_h}")
    end

    @logger.debug("Connecting to DB: adapter=#{@config.database[:adapter]}, path=#{@config.database[:path]}, table=#{@config.database[:table]}")
    db = DatabaseConnector.new(@config.database)
    inserted = db.save_collection(collection)
    stored_items = db.all
    @logger.info("Saved #{inserted} new items (total in DB: #{stored_items.count})")

    export_data = stored_items.map(&:to_h)
    base_name = "#{@config.output[:filename] || 'items'}_#{Time.now.strftime('%Y%m%d_%H%M%S')}"
    exporters = ExporterFactory.build_all(@config.output)
    exported_files = exporters.map do |exporter|
      path = exporter.export(export_data, base_name)
      @logger.info("Exported data to #{path}")
      path
    end

    {
      parsed: collection.count,
      inserted: inserted,
      total: stored_items.count,
      exported: exported_files
    }
  rescue ParserError, DatabaseError, ExportError => e
    @logger.error("Execution failed: #{e.message}")
    raise
  ensure
    db&.close
    @logger.debug("Database connection closed") if db
    @logger.info("Engine finished")
    @logger.close
  end
end