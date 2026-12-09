# Run with: bundle exec ruby _tests/date_archives.rb
require "jekyll"
require "tmpdir"
require "fileutils"
require "json"

ROOT = File.expand_path("..", __dir__)

def check(condition, message)
  raise message unless condition
end

def listed_posts(html)
  html.scan(/<ol reversed>(.*?)<\/ol>/m).flat_map do |list|
    list.first.scan(/<a href="([^"]+)"/).flatten
  end
end

def build(posts, **options)
  Dir.mktmpdir("date-archives-") do |source|
    %w[_plugins _layouts _includes _posts _drafts].each do |directory|
      FileUtils.mkdir_p(File.join(source, directory))
    end
    FileUtils.cp(File.join(ROOT, "_plugins/date_archives.rb"), File.join(source, "_plugins"))
    FileUtils.cp(File.join(ROOT, "_layouts/archive.html"), File.join(source, "_layouts"))
    %w[archive-intro.html archive-posts.html archive-rich-data.html].each do |name|
      FileUtils.cp(File.join(ROOT, "_includes", name), File.join(source, "_includes"))
    end
    %w[blog.html archive.html].each do |name|
      FileUtils.cp(File.join(ROOT, name), File.join(source, name))
    end
    File.write(File.join(source, "_layouts/page.html"), "<h1>{{ page.title }}</h1>{{ content }}")
    posts.each do |path, front_matter|
      File.write(File.join(source, path), "---\n#{front_matter}\n---\nArticle.\n")
    end
    config = Jekyll.configuration({
      "source" => source,
      "destination" => File.join(source, "_site"),
      "time" => Time.new(2023, 6, 1, 12, 0, 0, "+00:00"),
      "permalink" => "/:year/:month/:title/",
      "url" => "https://example.com",
      "baseurl" => "/preview",
      "future" => false,
      "quiet" => true
    }.merge(options.transform_keys(&:to_s)))
    site = Jekyll::Site.new(config)
    site.process
    site.pages.each do |page|
      html = File.read(page.destination(config["destination"]))
      scripts = html.scan(/<script type="application\/ld\+json">(.*?)<\/script>/m)
      data = scripts.map { |script| JSON.parse(script.first) }
      breadcrumbs = data.select { |item| item["@type"] == "BreadcrumbList" }
      check(breadcrumbs.size == 1, "Expected exactly one breadcrumb trail per archive")
      breadcrumb = breadcrumbs.first
      origin = "https://example.com/preview"
      archive_url = page.data.fetch("canonical", "#{origin}#{page.url}")
      check(breadcrumb["@context"] == "https://schema.org" && breadcrumb["@type"] == "BreadcrumbList", "Archives must use schema.org BreadcrumbList")
      check(breadcrumb["@id"] == "#{archive_url}#breadcrumb", "Breadcrumb IDs must use the archive's canonical URL")
      expected = [
        ["CSS Wizardry", "#{origin}/"],
        ["blog", "#{origin}/blog/"]
      ]
      if page.data["archive_scope"] != "all"
        expected << [page.data["archive_year"].to_s, "#{origin}/#{page.data['archive_year']}/"]
      end
      if page.data["archive_month"]
        expected << [Date::MONTHNAMES[page.data["archive_month"]], "#{origin}#{page.url}"]
      end
      items = breadcrumb.fetch("itemListElement")
      check(items.map { |item| [item["name"], item["item"]] } == expected, "Breadcrumbs must follow blog, year, and optional month with absolute URLs")
      check(items.map { |item| item["position"] } == (1..items.size).to_a, "Breadcrumb positions must be consecutive")
      check(items.all? { |item| item["@type"] == "ListItem" }, "Each breadcrumb must be a ListItem")

      collections = data.flat_map { |item| item.fetch("@graph", []) }.select { |item| item["@type"] == "CollectionPage" }
      check(collections.size == 1, "Expected exactly one CollectionPage per archive")
      collection = collections.first
      check(collection["url"] == archive_url && collection["@id"] == "#{archive_url}#webpage", "CollectionPage identity must use the archive's canonical URL")
      check(collection["name"] == page.data["title"] && collection["description"] == page.data["meta"], "CollectionPage metadata must describe the current archive")
      post_list = collection.fetch("mainEntity")
      expected_posts = page.data.fetch("archive_posts")
      check(post_list["@type"] == "ItemList" && post_list["@id"] == "#{archive_url}#posts", "ItemList identity must describe the current archive")
      check(post_list["numberOfItems"] == expected_posts.size, "ItemList count must match the selected posts, including zero")
      check(post_list["itemListOrder"] == "https://schema.org/ItemListOrderDescending", "ItemList must declare descending order")
      expected_entries = expected_posts.each_with_index.map do |post, index|
        {"@type" => "ListItem", "position" => index + 1,
         "url" => "#{origin}#{post.url}", "name" => post.data["title"]}
      end
      check(post_list["itemListElement"] == expected_entries, "ItemList entries must exactly match the selected posts in order")
      check(listed_posts(html) == expected_posts.map { |post| "/preview#{post.url}" }, "Visible posts must exactly match the structured list")
    end
    yield site, config["destination"]
  end
end

posts = {
  "_posts/2019-12-31-old.md" => "title: Old",
  "_posts/2021-01-01-first.md" => "title: First",
  "_posts/2021-01-02-second.md" => "title: Second",
  "_posts/2001-01-01-hidden.md" => "title: Hidden\npublished: false",
  "_posts/2024-01-01-future.md" => "title: Future",
  "_drafts/draft.md" => "title: Draft\ndate: 2022-01-01"
}

build(posts) do |site, destination|
  archives = site.pages.reject { |page| page.data["archive_scope"] == "all" }
  check(archives.size == 5 * 13, "Expected every year and month from 2019 through 2023")
  check(archives.map(&:url).uniq.size == archives.size, "Archive URLs must be unique")
  check(archives.none? { |page| page.url.start_with?("/2001/", "/2024/") }, "Hidden and future posts must not extend the archive range")

  january = archives.find { |page| page.url == "/2021/01/" }
  check(january.data["archive_posts"].map { |post| post.data["title"] } == %w[Second First], "Posts must be newest first")
  check(january.data["indexable"] != false, "Populated archives must be indexable")
  html = File.read(File.join(destination, "2021/01/index.html"))
  check(html.include?('href="/preview/2021/01/second/"'), "Post links must respect baseurl")
  check(html.include?('href="/preview/2021/"'), "Month archives must link to their year")
  check(html.include?("2</b> articles published in January 2021."), "Month counts must match their posts")
  check(html.index(">Second</a>") < html.index(">First</a>"), "Rendered posts must be newest first")

  year = File.read(File.join(destination, "2021/index.html"))
  (1..12).each do |month|
    check(year.include?(format('href="/preview/2021/%02d/"', month)), "Year archives must link to all twelve months")
  end
  ["/2020/", "/2021/02/", "/2022/", "/2023/"].each do |url|
    page = archives.find { |candidate| candidate.url == url }
    check(page.data["indexable"] == false && page.data["sitemap"] == false, "Empty archives must be excluded from indexing and the sitemap")
    empty = File.read(File.join(destination, url, "index.html"))
    check(empty.include?("No articles were published in #{page.data['archive_period']}."), "Empty archives must explain the empty period")
    check(empty.include?('href="/preview/blog/"'), "Empty archives must link back to the blog")
    check(!empty.include?("<ol reversed>"), "Empty archives must not render an empty post list")
  end
  check(!File.exist?(File.join(destination, "2021/13/index.html")), "Invalid months must not be generated")

  blog = File.read(File.join(destination, "blog/index.html"))
  legacy = File.read(File.join(destination, "archive/index.html"))
  check(listed_posts(blog).size == 3 && listed_posts(blog) == listed_posts(legacy), "Both full archives must list every visible post")
  check(blog.include?('id="year-2021"') && blog.include?('id="year-2019"'), "Existing year fragment identifiers must be preserved")
  check(blog.include?("Browse by year") && !blog.include?('href="#year-'), "Year navigation must link to archive pages")
  check(year.include?("Browse by month") && !html.include?("Browse by month"), "Month navigation belongs only on yearly archives")
  check(!year.include?('id="year-'), "Yearly archives must group by month rather than year")
  check(blog.include?("at random.") && !year.include?("at random."), "The full archive introduction must remain specific to the full archive")
  random_url = blog[/<a href="([^"]+)"><cite>/, 1]
  check(listed_posts(blog).include?(random_url), "The random article must respect baseurl and belong to the full archive")
  alias_page = site.pages.find { |page| page.url == "/archive/" }
  check(alias_page.data["canonical"] == "https://csswizardry.com/blog/" && alias_page.data["sitemap"] == false, "The legacy archive must preserve its canonical URL and sitemap exclusion")
  check(site.pages.all? { |page| page.data["regenerate"] == true }, "All archive views must regenerate during incremental previews")
end

build({}) do |site, destination|
  check(site.pages.size == 15, "A site without posts must still have both full archives, the current year and twelve months")
  check(File.read(File.join(destination, "2023/index.html")).include?("No articles were published in 2023."), "A site without posts must render its empty state")
  %w[blog archive].each do |name|
    html = File.read(File.join(destination, name, "index.html"))
    check(html.include?("No articles have been published yet."), "Empty full archives must render an empty state without a random post")
    check(!html.include?("Liquid Exception") && !html.include?("Browse by year"), "Empty full archives must omit year navigation and avoid errors")
  end
end

build(posts, future: true, show_drafts: true) do |site, _|
  check(site.pages.any? { |page| page.url == "/2024/01/" }, "Future posts must follow Jekyll's future setting")
  draft_year = site.pages.find { |page| page.url == "/2022/" }
  check(draft_year.data["archive_posts"].size == 1, "Draft previews must follow Jekyll's show_drafts setting")
end

build(posts, incremental: true) do |site, destination|
  post_path = File.join(site.source, "_posts/2020-02-01-added.md")
  File.write(post_path, "---\ntitle: Added\n---\nArticle.\n")
  site.process
  %w[blog archive 2020 2020/02].each do |directory|
    html = File.read(File.join(destination, directory, "index.html"))
    check(listed_posts(html).include?("/preview/2020/02/added/"), "Incremental builds must add new posts to every affected archive")
    check(!html.include?("No articles were published"), "Incremental builds must clear obsolete empty states")
  end
  february = site.pages.find { |page| page.url == "/2020/02/" }
  check(february.data["indexable"] != false && february.data["sitemap"] != false, "A newly populated month must become indexable")
  File.write(post_path, "---\ntitle: Updated\n---\nArticle.\n")
  site.process
  %w[blog archive 2020 2020/02].each do |directory|
    html = File.read(File.join(destination, directory, "index.html"))
    check(html.include?(">Updated</a>") && !html.include?(">Added</a>"), "Incremental builds must update post titles across affected archives")
  end
end

puts "Date archive checks passed."
