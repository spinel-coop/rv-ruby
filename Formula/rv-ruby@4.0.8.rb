require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT408 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.8.tar.gz"
  sha256 "0968e2ac4cbd6f1fd85d3092aed66cd3c2d8ba4a5e2493d6e6c6cb0c431897d2"
  depends_on "rv-portable-openssl" => :build
end
