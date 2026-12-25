require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT339 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.9.tar.gz"
  sha256 "d1991690a4e17233ec6b3c7844c1e1245c0adce3e00d713551d0458467b727b1"
  depends_on "rv-portable-openssl@3.5" => :build
end
