# frozen_string_literal: true

require "fileutils"
require "sqlite3"
require "digest"
require "json"
require "time"

require_relative "database_error"
require_relative "../item"
require_relative "../item_collection"

class SqliteAdapter
  def initialize(path:, table: "items")
    @path = path
    @table = table

    FileUtils.mkdir_p(File.dirname(@path))

    @db = SQLite3::Database.new(@path)
    @db.results_as_hash = true
    create_table
  rescue SQLite3::Exception => e
    raise DatabaseError, "Database initialization failed: #{e.message}"
  end

  def save(item)
    raise TypeError, "Expected Item, got #{item.class}" unless item.is_a?(Item)

    unique_key = build_unique_key(item)
    raw_query = <<~SQL
      INSERT OR IGNORE INTO #{@table} (unique_key, data, fetched_at)
      VALUES (?, ?, ?)
    SQL

    @db.execute(raw_query, [unique_key, JSON.generate(item.attributes), item.fetched_at.iso8601])
    @db.changes
  rescue SQLite3::Exception => e
    raise DatabaseError, "Failed to save item: #{e.message}"
  end

  def save_collection(item_collection)
    raise TypeError, "Expected ItemCollection, got #{item_collection.class}" unless item_collection.is_a?(ItemCollection)

    saved_count = 0
    @db.transaction do
      item_collection.each do |item|
        saved_count += save(item)
      end
    end

    saved_count
  rescue SQLite3::Exception => e
    raise DatabaseError, "Failed to save collection: #{e.message}"
  end

  def all
    raw_query = "SELECT data, fetched_at FROM #{@table}"
    raw_data = @db.execute(raw_query)

    items = raw_data.map do |row|
      attributes = JSON.parse(row["data"])
      fetched_at = Time.parse(row["fetched_at"])
      Item.new(attributes, fetched_at: fetched_at)
    end

    ItemCollection.new(items)
  rescue SQLite3::Exception => e
    raise DatabaseError, "Failed to fetch items: #{e.message}"
  end

  def close
    @db&.close
  rescue SQLite3::Exception => e
    raise DatabaseError, "Failed to close database: #{e.message}"
  end

  private def build_unique_key(item)
    identifier = item[:url] || item[:id] || item[:name] || item[:title] || item.attributes.values.first
    raw_key = "#{item[:source_url]}|#{identifier}"
    Digest::SHA256.hexdigest(raw_key)
  end

  private def create_table
    raw_query = <<~SQL
      CREATE TABLE IF NOT EXISTS #{@table} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        unique_key TEXT UNIQUE NOT NULL,
        data TEXT NOT NULL,
        fetched_at TEXT NOT NULL
      );
    SQL
    @db.execute(raw_query)
  end
end