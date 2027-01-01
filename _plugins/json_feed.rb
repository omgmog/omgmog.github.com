require "json"
require "time"
require "fileutils"
require "nokogiri"

# Writes /feed.json (JSON Feed 1.1) after the site is written, so it sees rendered content.
# Items carry _source.markdown and _source.comments from the JSON Feed Source draft RFC
# (https://github.com/bigwide-net/RFCs); readers that don't know it ignore them.
module Jekyll
  module JsonFeed
    ITEMS = 25

    def self.docs(site)
      all = site.posts.docs + %w[cardboctober lwal].flat_map { |c| site.collections[c]&.docs || [] }
      all.reject { |d| d.draft? || d.data["archived"] == true || d.data["published"] == false }
         .sort_by(&:date).reverse.first(ITEMS)
    end

    def self.text(html) = Nokogiri::HTML4.fragment(html.to_s).text.gsub(/\s+/, " ").strip

    def self.item(doc, site, base)
      url = "#{base}#{doc.url}"
      title = doc.data["title"].to_s
      title = "LWAL '#{doc.date.strftime('%y')} Week #{doc.data['slug'].to_s.sub('week-', '')}: #{title}" if doc.collection.label == "lwal"
      modified = doc.data["last_modified_at"]
      modified = Time.parse(modified.to_s) if modified && !modified.is_a?(Time)

      replies = site.data.dig("webmention_counts", doc.url, "replies").to_i
      issue = doc.data["comments_issue"].to_s
      replies += (site.data.dig("github_comments", issue, "comments") || []).size unless issue.empty?
      source = {}
      source["markdown"] = doc.data["_md"] if doc.data["_md"]
      source["comments"] = { "count" => replies, "total" => replies } if replies > 0 # comments are flat

      {
        "id" => url, "url" => url, "title" => title,
        "content_html" => FeedHtml.clean(doc.content, url, site.source),
        "summary" => text(doc.data["excerpt"].to_s),
        "date_published" => doc.date.xmlschema, "date_modified" => (modified || doc.date).xmlschema,
        "tags" => doc.data["tags"] || []
      }.tap { |h| h["_source"] = source unless source.empty? }
    end

    def self.write(site)
      base = "#{site.config['url']}#{site.config['baseurl']}"
      author = site.data["author"] || {}
      feed = {
        "version" => "https://jsonfeed.org/version/1.1",
        "title" => site.config["title"], "home_page_url" => "#{base}/", "feed_url" => "#{base}/feed.json",
        "description" => site.config["description"] || author["bio"],
        "icon" => site.config["icon"] || author["avatar"], "language" => "en-GB",
        "authors" => [{ "name" => site.config.dig("author", "name"), "url" => author["home"] }],
        "items" => docs(site).map { |d| item(d, site, base) }
      }
      path = File.join(site.dest, "feed.json")
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, JSON.generate(feed), encoding: "utf-8")
    end
  end
end

Jekyll::Hooks.register(:site, :post_write) { |site| Jekyll::JsonFeed.write(site) }
