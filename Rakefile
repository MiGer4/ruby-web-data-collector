# frozen_string_literal: true

require "fileutils"
require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec) do |t|
  t.rspec_opts = "--format documentation"
end

task default: :spec

desc "Run parser with default YAML config"
task :run do
  ruby "main.rb"
end

desc "Run a DSL job (default: dsl/cheap_books.rb)"
task :dsl, [:path] do |_t, args|
  job_path = args[:path] || "dsl/cheap_books.rb"
  ruby "main.rb", "-j", job_path
end

desc "Remove generated exports, logs, and SQLite database files"
task :clean do
  files = Dir.glob("output/*") + Dir.glob("logs/*.log") + Dir.glob("data/*.sqlite3")
  FileUtils.rm_f(files)
  puts "Cleaned #{files.size} file(s)."
end