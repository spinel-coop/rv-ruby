require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT404 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.4.tar.gz"
  sha256 "f35f6edfa3dabb3f723f9d0cf1906c6512ae77f4e412ab1e68cc6e91d230fa80"
  depends_on "rv-portable-openssl@3.5" => :build
end
