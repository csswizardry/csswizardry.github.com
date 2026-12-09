require "date"

module DateArchives
  class Generator < Jekyll::Generator
    priority :low

    def generate(site)
      # Jekyll has already applied its published, future, and draft settings.
      posts = site.posts.docs.sort_by(&:date).reverse
      site.pages.each do |page|
        next unless page.data["layout"] == "archive" && page.data["archive_scope"] == "all"

        page.data["archive_posts"] = posts
        page.data["regenerate"] = true
      end

      first_year = posts.last&.date&.year || site.time.year
      last_year = [site.time.year, posts.first&.date&.year || site.time.year].max
      years = posts.group_by { |post| post.date.year }

      (first_year..last_year).each do |year|
        year_posts = years.fetch(year, [])
        months = year_posts.group_by { |post| post.date.month }
        add_page(site, "#{year}/", year.to_s, year_posts, year)

        # Keep quiet months and whole quiet years browsable, too.
        (1..12).each do |month|
          period = "#{Date::MONTHNAMES[month]} #{year}"
          add_page(site, format("%d/%02d/", year, month), period,
                   months.fetch(month, []), year, month)
        end
      end
    end

    private

    def add_page(site, directory, period, posts, year, month = nil)
      page = Jekyll::PageWithoutAFile.new(site, site.source, directory, "index.html")
      page.data.merge!(
        "layout" => "archive",
        "archive_scope" => month ? "month" : "year",
        "title" => "Blog Archives: #{period}",
        "meta" => "CSS Wizardry articles published in #{period}.",
        "page-class" => "page--blog",
        "lux" => "Archive",
        "archive_year" => year,
        "archive_month" => month,
        "archive_period" => period,
        "archive_posts" => posts,
        # Incremental previews must pick up newly added or edited posts.
        "regenerate" => true
      )
      if posts.empty?
        page.data["indexable"] = false
        page.data["sitemap"] = false
      end
      site.pages << page
    end
  end
end
