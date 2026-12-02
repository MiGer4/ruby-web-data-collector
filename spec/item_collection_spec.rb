# frozen_string_literal: true

require_relative "../lib/item"
require_relative "../lib/item_collection"

RSpec.describe ItemCollection do
  let(:cheap_book)     { Item.new({ name: "Cheap Book", price: "£15.00" }) }
  let(:expensive_book) { Item.new({ name: "Expensive Book", price: "£50.00" }) }

  subject(:collection) do
    col = described_class.new
    col.add(cheap_book)
    col.add(expensive_book)
    col
  end

  it "counts added items" do
    expect(collection.count).to eq(2)
  end

  it "filters items with a block and returns an ItemCollection" do
    filtered = collection.filter_by { |item| item.price.delete("£").to_f < 30 }

    expect(filtered).to be_a(described_class)
    expect(filtered.count).to eq(1)
    expect(filtered.first.name).to eq("Cheap Book")
  end
end