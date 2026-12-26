require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT3413 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.13.tar.gz"
  sha256 "d0d3bf3dd8c224a3c3b7ecd816a0f1b2cbcf4f87b5afcbdbe91d3fef177f351a"
  depends_on "rv-portable-openssl" => :build
end
