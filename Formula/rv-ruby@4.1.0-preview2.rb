require File.expand_path("../Abstract/rv-ruby", __dir__)

class RvRubyAT410Preview2 < RvRuby
  url "https://cache.ruby-lang.org/pub/ruby/4.1/ruby-4.1.0-preview2.tar.gz"
  sha256 "1a7e6b5f74dd41f4ead4b7a5834a7bd824dbb9dccc44c209a94d890872eece4c"
  version "4.1.0-preview2"
  depends_on "rv-portable-openssl" => :build
end
