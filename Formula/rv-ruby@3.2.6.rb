require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT326 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.6.tar.gz"
  sha256 "d9cb65ecdf3f18669639f2638b63379ed6fbb17d93ae4e726d4eb2bf68a48370"
  depends_on "rv-portable-openssl@3.5" => :build
end
