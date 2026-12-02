# Web Data Collector (Ruby)

Консольний веб-парсер на Ruby з підтримкою конфігурації через YAML і власний Ruby DSL, пагінацією, збереженням даних у SQLite, експортом у різні формати, юніт-тестами на RSpec та автоматизацією через Rake.

## Основні можливості

- **Парсинг HTML** за допомогою `Mechanize` та `Nokogiri` з автоматичним перетворенням відносних посилань (`href`, `src`) на абсолютні.
- **Пагінація** через CSS-селектор кнопки переходу (`next_page_selector`) та ліміт сторінок (`max_pages`).
- **Два режими конфігурації:** стандартний YAML (`config/settings.yml`) та власний Ruby DSL (`dsl/*.rb`) із підтримкою довільних блоків фільтрації (`filter { |item| ... }`).
- **Збереження даних:** адаптер `SqliteAdapter` для SQLite з підтримкою бази в оперативній пам'яті (`:memory:`) для ізольованих тестів.
- **Експорт даних:** фабрика експортерів (`JSON`, `CSV`, `XML`, `TXT` тощо) з можливістю перевизначення форматів прямо з CLI (`-f`).
- **Логування:** централізований `LoggerManager` із записом подій у консоль та файл.
- **Тестування та автоматизація:** юніт-тести на `RSpec` без реальних мережевих запитів і набір тасок у `Rakefile`.

## Структура проєкту

```text
.
├── config/
│   └── settings.yml             # Базова YAML-конфігурація
├── dsl/
│   └── cheap_books.rb           # Приклад DSL-джобу з фільтрацією та пагінацією
├── lib/
│   ├── db/
│   │   └── sqlite_adapter.rb    # Адаптер для роботи з SQLite
│   ├── dsl/
│   │   ├── collector.rb         # Точка запуску DSL-файлів
│   │   ├── config_builder.rb    # Обробник верхнього рівня DSL
│   │   └── source_builder.rb    # Обробник секції source (поля, пагінація, фільтр)
│   ├── exporters/               # Експортери (JSON, CSV, XML, TXT) та ExporterFactory
│   ├── configurator.rb          # Завантаження YAML-конфігурації
│   ├── database_connector.rb    # Підключення відповідного адаптера БД
│   ├── engine.rb                # Основний пайплайн (парсинг → фільтр → БД → експорт)
│   ├── item.rb                  # Модель одного спарсеного запису
│   ├── item_collection.rb       # Колекція записів із методом filter_by
│   ├── logger_manager.rb        # Налаштування логера
│   └── simple_website_parser.rb # HTML-парсер із підтримкою пагінації
├── spec/
│   ├── dsl_spec.rb              # Тести ConfigBuilder та блоків фільтрації
│   ├── exporters_spec.rb        # Тести JSON/CSV експортерів у тимчасовій папці
│   ├── item_collection_spec.rb  # Тести колекції та filter_by
│   ├── parser_spec.rb           # Тести парсера на моковому HTML
│   ├── sqlite_adapter_spec.rb   # Тести SQLite у режимі :memory:
│   └── spec_helper.rb           # Конфігурація RSpec
├── Gemfile                      # Залежності проєкту
├── Rakefile                     # Таски для тестів, запуску та очищення
├── .gitignore                   # Ігнорування тимчасових файлів, БД та логів
└── main.rb                      # Точка входу CLI (OptionParser)
```

## Вимоги та встановлення

Потрібен **Ruby 3.x** та **Bundler**.

```bash
git clone <url-вашого-репозиторію>
cd <назва-папки>
bundle install
```

## Використання

### Запуск через CLI (`main.rb`)

```bash
# Запуск із базовим YAML-конфігом (config/settings.yml)
bundle exec ruby main.rb

# Запуск DSL-джобу
bundle exec ruby main.rb -j dsl/cheap_books.rb

# Перевизначення форматів експорту з консолі (-f / --formats)
bundle exec ruby main.rb -j dsl/cheap_books.rb -f xml,txt
bundle exec ruby main.rb -f json
```

### Запуск через Rakefile

```bash
bundle exec rake                    # Прогнати всі RSpec-тести (таска за замовчуванням)
bundle exec rake run                # Запустити парсер із YAML-конфігом
bundle exec rake dsl                # Запустити dsl/cheap_books.rb
bundle exec rake "dsl[dsl/job.rb]"  # Запустити вказаний DSL-файл
bundle exec rake clean              # Очистити output/, logs/*.log та data/*.sqlite3
bundle exec rake -T                 # Показати список усіх доступних тасок
```

## Приклад Ruby DSL (`dsl/cheap_books.rb`)

```ruby
app name: "web_data_collector", log_level: :info

source "[https://books.toscrape.com/](https://books.toscrape.com/)" do
  timeout 10
  item_selector "article.product_pod"
  next_page_selector "li.next a"
  max_pages 3

  field :name,  selector: "h3 a", attribute: "title"
  field :price, selector: ".price_color"
  field :url,   selector: "h3 a", attribute: "href"

  filter { |item| item.price.delete("£").to_f < 30 }
end

database adapter: :sqlite, path: "data/items.sqlite3", table: "cheap_books"
output   directory: "output", filename: "cheap_books", formats: %i[json csv]
```

## Тестування

Усі тести виконуються локально без доступу до мережі: HTML-сторінки імітуються через `Mechanize::Page`, експорт перевіряється в `Dir.mktmpdir`, а SQLite працює в режимі `:memory:`.

```bash
bundle exec rspec --format documentation
```