require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT400Preview2 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.0-preview2.tar.gz"
  sha256 "0a3330dae710302e11f7f0323e83219ab3c6517984691a312c662f329c5120e1"
  version "4.0.0-preview2"
  depends_on "rv-portable-openssl@3.5" => :build
end
