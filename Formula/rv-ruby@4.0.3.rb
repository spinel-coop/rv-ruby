require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT403 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.3.tar.gz"
  sha256 "77964acc370d5c8375b9502e5ba6c13c03ef91ab9eb9f521c84fb42b9c9a6b0f"
  depends_on "rv-portable-openssl@3.5" => :build
end
