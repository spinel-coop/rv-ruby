require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT350Preview1 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/3.5/ruby-3.5.0-preview1.tar.gz"
  sha256 "ecf09c7eb902e91cdaf9cc553cd00cca9b848b3fc0e14297850f9ab08cdd46f0"
  version "3.5.0-preview1"
  depends_on "rv-portable-openssl@3.5" => :build
end
