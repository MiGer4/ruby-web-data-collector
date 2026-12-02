# frozen_string_literal: true

require_relative "db/database_error"
require_relative "db/sqlite_adapter"

class DatabaseConnector
  def initialize(config)
    config = config.transform_keys(&:to_sym)

    @adapter = case config[:adapter].to_s.downcase
               when "sqlite"
                 SqliteAdapter.new(
                   path: config[:path].to_s,
                   table: (config[:table] || "items").to_s
                 )
               else
                 raise ArgumentError, "Unsupported database adapter: #{config[:adapter].inspect}"
               end
  end

  def save(item) = @adapter.save(item)
  def save_collection(collection) = @adapter.save_collection(collection)
  def all = @adapter.all
  def close = @adapter.close
end