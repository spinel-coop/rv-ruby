require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT3312 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.12.tar.gz"
  sha256 "b06d63beae271933033e27f0a389bc582a009e7845357d44365c39de525a051b"
  depends_on "rv-portable-openssl" => :build
end
