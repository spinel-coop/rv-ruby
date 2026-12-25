require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT330 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.0.tar.gz"
  sha256 "96518814d9832bece92a85415a819d4893b307db5921ae1f0f751a9a89a56b7d"
  depends_on "rv-portable-openssl@3.5" => :build
end
