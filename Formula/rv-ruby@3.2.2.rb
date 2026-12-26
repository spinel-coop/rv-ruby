require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT322 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.2.tar.xz"
  sha256 "4b352d0f7ec384e332e3e44cdbfdcd5ff2d594af3c8296b5636c710975149e23"
  depends_on "rv-portable-openssl@3.5" => :build
end
