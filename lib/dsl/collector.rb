# frozen_string_literal: true

require_relative "../engine"
require_relative "config_builder"

class Collector
  def self.run(&block)
    builder = ConfigBuilder.new
    builder.instance_eval(&block)
    Engine.new(builder).run
  end
  
  def self.run_file(path)
    builder = ConfigBuilder.new
    builder.instance_eval(File.read(path), path)
    Engine.new(builder).run
  end
end