require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT3411 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.11.tar.gz"
  sha256 "5c22be44524312b3d433d68739bcc530633b1da5ef8ba0afa0a37680da17d3de"
  depends_on "rv-portable-openssl" => :build
end
