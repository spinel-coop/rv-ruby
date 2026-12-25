require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT3314 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.14.tar.gz"
  sha256 "d0438ee291b0cacaf97c7a71df4c939d7f3265c8c2d1b8ffe27311f71fc680b0"
  depends_on "rv-portable-openssl" => :build
end
