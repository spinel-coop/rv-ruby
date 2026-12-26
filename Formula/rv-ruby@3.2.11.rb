require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT3211 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.11.tar.gz"
  sha256 "b3eeabd6636f334531db3ffdc3229eb05e524740e6c84fdc043720573cf2f8b2"
  depends_on "rv-portable-openssl@3.5" => :build
end
