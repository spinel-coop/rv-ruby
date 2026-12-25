require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT3210 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.10.tar.gz"
  sha256 "880acb05e08da8c559c56a13e512bae1b472da67c72ebb750c765f9c2134e689"
  depends_on "rv-portable-openssl@3.5" => :build
end
