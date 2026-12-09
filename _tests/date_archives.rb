# Run with: bundle exec ruby _tests/date_archives.rb
require "jekyll"
require "tmpdir"
require "fileutils"
require "json"

ROOT = File.expand_path("..", __dir__)

def check(condition, message)
  raise message unless condition
end

def build(posts, **options)
  Dir.mktmpdir("date-archives-") do |source|
    %w[_plugins _layouts _posts _drafts].each do |directory|
      FileUtils.mkdir_p(File.join(source, directory))
    end
    FileUtils.cp(File.join(ROOT, "_plugins/date_archives.rb"), File.join(source, "_plugins"))
    FileUtils.cp(File.join(ROOT, "_layouts/date-archive.html"), File.join(source, "_layouts"))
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
      breadcrumbs = scripts.map { |script| JSON.parse(script.first) }
      check(breadcrumbs.size == 1, "Expected exactly one breadcrumb trail per archive")
      breadcrumb = breadcrumbs.first
      origin = "https://example.com/preview"
      check(breadcrumb["@context"] == "https://schema.org" && breadcrumb["@type"] == "BreadcrumbList", "Archives must use schema.org BreadcrumbList")
      check(breadcrumb["@id"] == "#{origin}#{page.url}#breadcrumb", "Breadcrumb IDs must use the archive's absolute URL")
      expected = [
        ["CSS Wizardry", "#{origin}/"],
        ["blog", "#{origin}/blog/"],
        [page.data["archive_year"].to_s, "#{origin}/#{page.data['archive_year']}/"]
      ]
      if page.data["archive_month"]
        expected << [Date::MONTHNAMES[page.data["archive_month"]], "#{origin}#{page.url}"]
      end
      items = breadcrumb.fetch("itemListElement")
      check(items.map { |item| [item["name"], item["item"]] } == expected, "Breadcrumbs must follow blog, year, and optional month with absolute URLs")
      check(items.map { |item| item["position"] } == (1..items.size).to_a, "Breadcrumb positions must be consecutive")
      check(items.all? { |item| item["@type"] == "ListItem" }, "Each breadcrumb must be a ListItem")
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
  archives = site.pages.select { |page| page.data["layout"] == "date-archive" }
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
end

build({}) do |site, destination|
  check(site.pages.size == 13, "A site without posts must still have the current year and twelve months")
  check(File.read(File.join(destination, "2023/index.html")).include?("No articles were published in 2023."), "A site without posts must render its empty state")
end

build(posts, future: true, show_drafts: true) do |site, _|
  check(site.pages.any? { |page| page.url == "/2024/01/" }, "Future posts must follow Jekyll's future setting")
  draft_year = site.pages.find { |page| page.url == "/2022/" }
  check(draft_year.data["archive_posts"].size == 1, "Draft previews must follow Jekyll's show_drafts setting")
end

puts "Date archive checks passed."
