require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT400Preview3 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.0-preview3.tar.gz"
  sha256 "43d0926e776fbd5599adcc7bccb4ccc804e109f402a2068607a2a86562c2cdc0"
  version "4.0.0-preview3"
  depends_on "rv-portable-openssl@3.5" => :build
end
