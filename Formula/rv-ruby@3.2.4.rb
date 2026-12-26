require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT324 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.4.tar.gz"
  sha256 "c72b3c5c30482dca18b0f868c9075f3f47d8168eaf626d4e682ce5b59c858692"
  depends_on "rv-portable-openssl@3.5" => :build
end
