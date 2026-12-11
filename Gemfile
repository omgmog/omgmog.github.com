source "https://rubygems.org"

gem "jekyll", "~> 4.3"
gem "jekyll-sitemap"
gem "kramdown-parser-gfm"
gem "webrick", "~> 1.8"  # Required for Ruby 3.0+
gem "base64"  # No longer a default gem as of Ruby 3.4, needed by safe_yaml
gem "bigdecimal"  # No longer a default gem as of Ruby 3.4, needed by liquid
gem "csv"  # No longer a default gem as of Ruby 3.4, needed by jekyll 4.3
gem "html_to_plain_text", "~> 1.0"  # For .txt format generation

# Build enhancements
gem "terser", "~> 1.2"  # JS minification
gem "htmlcompressor", "~> 0.4.0"  # HTML minification
gem "mini_magick", "~> 4.12"  # Image optimization

if ENV["THEME_PATH"]  # local dev: build against a checkout of the theme (see docker-compose.yml)
  gem "omgmog-theme", path: ENV["THEME_PATH"]
else
  gem "omgmog-theme", git: "https://github.com/omgmog/omgmog-theme-jekyll", tag: "v0.1.1"
end
