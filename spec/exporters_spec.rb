# frozen_string_literal: true

require "tmpdir"
require "json"
require "csv"
require_relative "../lib/exporters/json_exporter"
require_relative "../lib/exporters/csv_exporter"

RSpec.describe "Exporters" do
  let(:sample_data) do
    [
      { name: "Book A", price: "£10.00" },
      { name: "Book B", price: "£25.50" }
    ]
  end

  it "exports valid JSON" do
    Dir.mktmpdir do |dir|
      path = JsonExporter.new(dir).export(sample_data, "books")
      expect(File.exist?(path)).to be true

      parsed = JSON.parse(File.read(path))
      expect(parsed.size).to eq(2)
      expect(parsed.first["name"]).to eq("Book A")
    end
  end

  it "exports valid CSV with headers" do
    Dir.mktmpdir do |dir|
      path = CsvExporter.new(dir).export(sample_data, "books")
      expect(File.exist?(path)).to be true

      rows = CSV.read(path, headers: true)
      expect(rows.size).to eq(2)
      expect(rows.first["price"]).to eq("£10.00")
    end
  end
end