require "nokogiri"
require "uri"

# Cleans rendered post HTML for feed.json per the Feed HTML RFC
# (https://github.com/bigwide-net/RFCs/blob/main/HTML/Feed-HTML.md):
# allowlisted tags/attributes only, absolute URLs, and width/height on local
# images (read from the file headers). Feed output only; site pages are untouched.
module Jekyll
  module FeedHtml
    DROP = %w[script style svg math textarea option form input button select object embed canvas frame template].freeze
    ATTRS = {
      "a" => %w[href], "img" => %w[src alt width height loading srcset sizes],
      "source" => %w[src srcset sizes type media], "blockquote" => %w[cite], "q" => %w[cite],
      "audio" => %w[src controls preload], "video" => %w[src controls width height poster preload],
      "track" => %w[src kind srclang label default],
      "iframe" => %w[src width height frameborder allowfullscreen allow],
      "ol" => %w[start type reversed], "li" => %w[value], "td" => %w[colspan rowspan headers],
      "th" => %w[colspan rowspan headers scope], "col" => %w[span], "colgroup" => %w[span],
      "time" => %w[datetime], "details" => %w[open]
    }.freeze
    GLOBAL = %w[title lang dir id].freeze
    TAGS = (%w[p br hr h1 h2 h3 h4 h5 h6 ul ol li dl dt dd b i u s strike strong em mark small del ins sub sup
               a img figure figcaption picture source blockquote q cite code pre kbd samp var
               table thead tbody tfoot tr th td caption colgroup col div span article section aside details summary
               time audio video track iframe]).freeze
    URL_ATTRS = %w[href src poster cite srcset].freeze
    IFRAME_HOSTS = %w[youtube.com youtube-nocookie.com vimeo.com twitter.com x.com cdn.jwplayer.com
                      player.simplecast.com player.captivate.fm].freeze

    # Width/height from the file header (PNG, GIF, JPEG, WebP), or nil.
    def self.dimensions(path)
      File.open(path, "rb") do |f|
        head = f.read(32).to_s
        if head.start_with?("\x89PNG".b) then return head[16, 8].unpack("NN")
        elsif head.start_with?("GIF8") then return head[6, 4].unpack("vv")
        elsif head[0, 4] == "RIFF" && head[8, 4] == "WEBP" then return webp(head)
        elsif head.start_with?("\xFF\xD8".b) then return jpeg(f)
        end
      end
      nil
    rescue SystemCallError
      nil
    end

    def self.webp(head)
      case head[12, 4]
      when "VP8X" then [(head[24, 3] + "\0".b).unpack1("V") + 1, (head[27, 3] + "\0".b).unpack1("V") + 1]
      when "VP8 " then head[26, 4].unpack("vv").map { |v| v & 0x3FFF }
      when "VP8L"
        b = head[21, 4].unpack1("V")
        [(b & 0x3FFF) + 1, ((b >> 14) & 0x3FFF) + 1]
      end
    end

    def self.jpeg(f)
      f.seek(2)
      loop do
        marker = f.read(4) or return nil
        return nil unless marker.getbyte(0) == 0xFF
        code, len = marker.getbyte(1), marker[2, 2].unpack1("n")
        if (0xC0..0xCF).cover?(code) && ![0xC4, 0xC8, 0xCC].include?(code)
          h, w = f.read(5)[1, 4].unpack("nn")
          return [w, h]
        end
        f.seek(len - 2, IO::SEEK_CUR)
      end
    end

    def self.absolute(value, base)
      uri = URI.join(base, value.strip)
      uri.to_s
    rescue URI::Error
      nil
    end

    def self.allowed_url?(tag, attr, url)
      scheme = url[/\A([a-z][a-z0-9+.-]*):/i, 1]&.downcase
      return true if scheme.nil?
      ok = attr == "href" && tag == "a" ? %w[http https mailto tel] : %w[http https]
      ok.include?(scheme) || (tag == "img" && attr == "src" && url.start_with?("data:image/") && url.size < 50_000)
    end

    def self.iframe_ok?(src)
      host = URI(src).host.to_s.downcase
      IFRAME_HOSTS.any? { |h| host == h || host.end_with?(".#{h}") }
    rescue URI::Error
      false
    end

    def self.clean(html, base, source_dir)
      frag = Nokogiri::HTML4::DocumentFragment.parse(html.to_s)

      # The figure include lazy-loads YouTube behind <div data-src>; the feed gets a real iframe.
      frag.css("div[data-src]").each do |div|
        div.replace(%(<iframe src="#{div["data-src"]}" width="560" height="315" allowfullscreen></iframe>))
      end

      frag.xpath(".//*").each do |node|
        tag = node.name
        if DROP.include?(tag) then node.remove
        elsif !TAGS.include?(tag) then node.replace(node.children)
        else
          keep = GLOBAL + (ATTRS[tag] || [])
          node.attribute_nodes.each { |a| a.remove unless keep.include?(a.name) }
          URL_ATTRS.each do |attr|
            next unless node[attr]
            url = absolute(node[attr], base)
            url && allowed_url?(tag, attr, url) ? node[attr] = url : node.remove_attribute(attr)
          end
          if tag == "iframe" && !(node["src"] && iframe_ok?(node["src"]))
            node.replace(node["src"] ? %(<p><a href="#{node["src"]}">#{node["src"]}</a></p>) : "")
          elsif tag == "img"
            node["alt"] ||= ""
            path = node["src"].to_s[%r{\Ahttps?://[^/]+(/images/[^?#]+)}, 1]
            if path && !node["width"] && (dims = dimensions(File.join(source_dir, URI.decode_www_form_component(path))))
              node["width"], node["height"] = dims
            end
          end
        end
      end
      frag.to_html(encoding: "UTF-8")
    end
  end

  module FeedHtmlFilter
    def feed_html(input, post_url)
      site = @context.registers[:site]
      base = URI.join(site.config["url"], post_url).to_s
      FeedHtml.clean(input, base, site.source)
    end
  end
end

Liquid::Template.register_filter(Jekyll::FeedHtmlFilter)
