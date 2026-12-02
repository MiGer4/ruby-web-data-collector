# frozen_string_literal: true

require_relative "../lib/item"
require_relative "../lib/item_collection"
require_relative "../lib/db/sqlite_adapter"

RSpec.describe SqliteAdapter do
  subject(:adapter) { described_class.new(path: ":memory:", table: "items") }

  after { adapter.close if adapter.respond_to?(:close) }

  let(:collection) do
    col = ItemCollection.new
    col.add(Item.new({ name: "Book 1", price: "£10.00", url: "book-1" }))
    col.add(Item.new({ name: "Book 2", price: "£20.00", url: "book-2" }))
    col
  end

  it "saves an ItemCollection and reads records back" do
    adapter.save_collection(collection)
    records = adapter.all

    expect(records.size).to eq(2)
    expect(records.first[:name] || records.first["name"]).to eq("Book 1")
  end

  it "raises TypeError if given something other than ItemCollection" do
    expect { adapter.save_collection([]) }.to raise_error(TypeError, /Expected ItemCollection/)
  end
end