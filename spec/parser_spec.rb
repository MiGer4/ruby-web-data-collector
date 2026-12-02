# frozen_string_literal: true

require "mechanize"
require_relative "../lib/simple_website_parser"

RSpec.describe SimpleWebsiteParser do
  let(:fake_html) do
    <<~HTML
      <html>
        <body>
          <article class="product_pod">
            <h3><a href="book-1.html" title="Clean Code">Clean Code</a></h3>
            <p class="price_color">£24.99</p>
          </article>
          <article class="product_pod">
            <h3><a href="book-2.html" title="Pragmatic Programmer">Pragmatic Programmer</a></h3>
            <p class="price_color">£35.50</p>
          </article>
        </body>
      </html>
    HTML
  end

  let(:source_config) do
    {
      url: "https://example.com/",
      timeout: 5,
      item_selector: "article.product_pod",
      fields: {
        name:  { selector: "h3 a", attribute: "title" },
        price: { selector: ".price_color" },
        url:   { selector: "h3 a", attribute: "href" }
      }
    }
  end

  before do
    agent = Mechanize.new
    fake_page = Mechanize::Page.new(
      URI("https://example.com/"),
      { "content-type" => "text/html; charset=utf-8" },
      fake_html,
      200,
      agent
    )
    allow_any_instance_of(Mechanize).to receive(:get).and_return(fake_page)
  end

  it "parses HTML items into an ItemCollection" do
    collection = described_class.new(source_config).parse

    expect(collection).to be_a(ItemCollection)
    expect(collection.count).to eq(2)
    expect(collection.first.name).to eq("Clean Code")
    expect(collection.first.price).to eq("£24.99")
    expect(collection.first.url).to eq("https://example.com/book-1.html")
  end
end