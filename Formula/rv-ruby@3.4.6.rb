require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT346 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.6.tar.gz"
  sha256 "e3c19ab9e8f41b3723124fbc0114cde7cbf55e65aa9c58c12acd89ec9c0dd1b9"
  depends_on "rv-portable-openssl@3.5" => :build
end
