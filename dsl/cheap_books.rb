app name: "web_data_collector", log_level: :info, log_file: "logs/app.log"

source "https://books.toscrape.com/" do
  timeout 15
  item_selector "article.product_pod"

  field :name,         selector: "h3 a", attribute: "title"
  field :price,        selector: ".price_color"
  field :availability, selector: ".instock.availability"
  field :url,          selector: "h3 a", attribute: "href"

  next_page_selector "li.next a"
  max_pages 3

  filter { |item| item.price.delete("£").to_f < 30 }
end

database adapter: :sqlite, path: "data/items.sqlite3", table: "items"
output   directory: "output", filename: "cheap_books", formats: %i[json csv]