# frozen_string_literal: true

require "optparse"
require_relative "lib/engine"
require_relative "lib/dsl/collector"

options = { config: "config/settings.yml" }

OptionParser.new do |opts|
  opts.banner = "Usage: bundle exec ruby main.rb [options]"

  opts.on("-c", "--config PATH", "Run with YAML config (default: config/settings.yml)") do |path|
    options[:config] = path
  end

  opts.on("-j", "--job PATH", "Run a Ruby DSL job file (e.g. jobs/cheap_books.rb)") do |path|
    options[:job] = path
  end

  opts.on("-h", "--help", "Show this help") do
    puts opts
    exit
  end
  
  opts.on("-f", "--formats LIST", "Override export formats (e.g. json,csv,xml)") do |list|
    options[:formats] = list.split(",").map { |f| f.strip.to_sym }
  end
end.parse!

begin
  stats = if options[:job]
            Collector.run_file(options[:job])
          else
            Engine.new(options[:config]).run
          end

  puts "Done! Parsed: #{stats[:parsed]}, Inserted: #{stats[:inserted]}, Total in DB: #{stats[:total]}"
  puts "Exported files: #{stats[:exported].join(', ')}"
rescue ConfigError, ParserError, DatabaseError, ExportError, Errno::ENOENT => e
  warn "Execution error: #{e.message}"
  exit 1
end