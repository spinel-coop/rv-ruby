require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT331 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.1.tar.gz"
  sha256 "8dc2af2802cc700cd182d5430726388ccf885b3f0a14fcd6a0f21ff249c9aa99"
  depends_on "rv-portable-openssl@3.5" => :build
end
