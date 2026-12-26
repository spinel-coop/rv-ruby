require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT407 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.7.tar.gz"
  sha256 "911ace20f90d068ca0e4dda6d0e4f0f81e52e52f2dd4f4004c721e253412e82d"
  depends_on "rv-portable-openssl" => :build
end
