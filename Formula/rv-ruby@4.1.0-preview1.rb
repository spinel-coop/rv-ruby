require File.expand_path("../Abstract/rv-ruby", __dir__)

class RvRubyAT410Preview1 < RvRuby
  url "https://cache.ruby-lang.org/pub/ruby/4.1/ruby-4.1.0-preview1.tar.gz"
  sha256 "fb530bb88e90de3ae91c1310a27ae090e6bd989b8726de50ef12a890a85b88ef"
  version "4.1.0-preview1"
  depends_on "rv-portable-openssl" => :build
end
