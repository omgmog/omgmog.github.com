require "fileutils"

# Publishes each post's Markdown at /post/<slug>.md (alongside the .txt format) and
# exposes it as doc.data["_md"] for feed.json's _source.markdown. Liquid is rendered
# first, so {% include posts/figure.html %} becomes ![alt](url) rather than template tags.
module Jekyll
  module MarkdownGenerator
    COLLECTIONS = %w[posts cardboctober].freeze

    def self.wanted?(doc)
      COLLECTIONS.include?(doc.collection&.label) && doc.output_ext == ".html" && doc.data["published"] != false
    end

    def self.path_for(doc)
      "/#{doc.collection.label == 'posts' ? 'post' : doc.collection.label}/#{doc.data['slug']}.md"
    end

    def self.generate(doc, payload)
      site = doc.site
      info = { registers: { site: site, page: payload["page"] } }
      md = site.liquid_renderer.file(doc.path).parse(doc.content).render!(payload, info)
      url = site.config["url"].to_s
      md = md.gsub(%r{<div[^>]+data-src="([^"]+)"[^>]*>.*?</div>}m) { "\n#{$1}\n" }
      md = md.gsub(%r{<picture>.*?<img[^>]*?src="([^"]*)"[^>]*?alt="([^"]*)"[^>]*>.*?</picture>}m) do
        src = $1.start_with?("/") ? "#{url}#{$1}" : $1
        "![#{$2}](#{src})"
      end
      md = md.gsub(%r{</?figure[^>]*>}, "").gsub(%r{<figcaption>(.*?)</figcaption>}m, '\1')
      md = md.gsub("](/", "](#{url}/").gsub(/\n{3,}/, "\n\n").strip
      "# #{doc.data['title']}\n\n#{md}\n\n---\n\nOriginally published at #{url}#{doc.url}\n"
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  (site.posts.docs + (site.collections["cardboctober"]&.docs || [])).each do |doc|
    next unless Jekyll::MarkdownGenerator.wanted?(doc)
    doc.data["alternates"] ||= []
    doc.data["alternates"].reject! { |a| a["type"] == "text/markdown" }
    doc.data["alternates"] << { "type" => "text/markdown", "href" => Jekyll::MarkdownGenerator.path_for(doc), "title" => "markdown" }
  end
end

Jekyll::Hooks.register :documents, :pre_render do |doc, payload|
  next unless Jekyll::MarkdownGenerator.wanted?(doc)
  doc.data["_md"] = Jekyll::MarkdownGenerator.generate(doc, payload)
end

Jekyll::Hooks.register :site, :post_write do |site|
  (site.posts.docs + (site.collections["cardboctober"]&.docs || [])).each do |doc|
    next unless (md = doc.data["_md"])
    path = File.join(site.dest, Jekyll::MarkdownGenerator.path_for(doc))
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, md, encoding: "utf-8")
  end
end
