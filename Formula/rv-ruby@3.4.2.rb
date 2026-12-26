require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT342 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.2.tar.gz"
  sha256 "41328ac21f2bfdd7de6b3565ef4f0dd7543354d37e96f157a1552a6bd0eb364b"
  depends_on "rv-portable-openssl@3.5" => :build
end
