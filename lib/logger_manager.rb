# frozen_string_literal: true

require "logger"
require "fileutils"

class LoggerManager
  LEVELS = {
    "debug" => Logger::DEBUG,
    "info"  => Logger::INFO,
    "warn"  => Logger::WARN,
    "error" => Logger::ERROR,
    "fatal" => Logger::FATAL
  }.freeze
  COLORS = {
    "DEBUG" => "\e[36m", # cyan
    "INFO"  => "\e[32m", # green
    "WARN"  => "\e[33m", # yellow
    "ERROR" => "\e[31m", # red
    "FATAL" => "\e[35m"  # magenta
  }.freeze
  RESET = "\e[0m"

  def initialize(config = {})
    config = config.transform_keys(&:to_sym)
    log_file = config[:log_file] || "logs/app.log"
    FileUtils.mkdir_p(File.dirname(log_file))

    @logger = Logger.new(log_file)
    @logger.progname = config[:name] || "app"
    @logger.level = LEVELS.fetch(config[:log_level].to_s.downcase, Logger::INFO)

    @console = Logger.new($stdout)
    @console.progname = @logger.progname
    @console.level = @logger.level
    @console.formatter = proc do |severity, time, progname, msg|
      color = COLORS[severity] || ""
      "#{color}[#{time.strftime('%H:%M:%S')}] #{severity.ljust(5)}#{RESET} -- #{progname}: #{msg}\n"
    end
  end

  def debug(msg)
    @logger.debug(msg)
    @console.debug(msg)
  end

  def info(msg)
    @logger.info(msg)
    @console.info(msg)
  end

  def warn(msg)
    @logger.warn(msg)
    @console.warn(msg)
  end

  def error(msg)
    @logger.error(msg)
    @console.error(msg)
  end

  def close = @logger.close
end