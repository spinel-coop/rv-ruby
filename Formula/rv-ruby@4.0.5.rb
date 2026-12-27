require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT405 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.5.tar.gz"
  sha256 "7d6149079a63f8ae1d326c9fa65c6019ba2dc3155eae7b39159817911c88958e"
  depends_on "rv-portable-openssl@3.5" => :build
end
