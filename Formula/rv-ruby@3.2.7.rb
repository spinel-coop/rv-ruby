require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT327 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.7.tar.gz"
  sha256 "8488fa620ff0333c16d437f2b890bba3b67f8745fdecb1472568a6114aad9741"
  depends_on "rv-portable-openssl@3.5" => :build
end
