require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT328 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.8.tar.gz"
  sha256 "77acdd8cfbbe1f8e573b5e6536e03c5103df989dc05fa68c70f011833c356075"
  depends_on "rv-portable-openssl@3.5" => :build
end
