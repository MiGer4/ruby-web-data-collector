# frozen_string_literal: true

require_relative "../lib/dsl/config_builder"

RSpec.describe ConfigBuilder do
  subject(:builder) { described_class.new }

  before do
    builder.instance_eval do
      app name: "test_app", log_level: :debug

      source "https://example.com/" do
        timeout 10
        item_selector ".card"
        field :title, selector: "h2"
        field :url,   selector: "a", attribute: "href"
        filter { |item| item[:price] < 20 }
      end

      database adapter: :sqlite, path: "data/test.sqlite3", table: "items"
      output   directory: "output", filename: "test", formats: %i[json csv]
    end
  end

  it "parses application, database, and output sections" do
    expect(builder.application[:name]).to eq("test_app")
    expect(builder.database[:adapter]).to eq(:sqlite)
    expect(builder.output[:formats]).to eq(%i[json csv])
  end

  it "parses source fields and stores filter proc" do
    expect(builder.source[:url]).to eq("https://example.com/")
    expect(builder.source[:timeout]).to eq(10)
    expect(builder.source[:fields][:url]).to eq({ selector: "a", attribute: "href" })
    expect(builder.source[:filter]).to be_a(Proc)
    expect(builder.source[:filter].call(price: 15)).to be true
    expect(builder.source[:filter].call(price: 25)).to be false
  end
end