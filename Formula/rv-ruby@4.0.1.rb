require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT401 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.1.tar.gz"
  sha256 "3924be2d05db30f4e35f859bf028be85f4b7dd01714142fd823e4af5de2faf9d"
  depends_on "rv-portable-openssl@3.5" => :build
end
