require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT348 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.8.tar.gz"
  sha256 "53c4ddad41fbb6189f1f5ee0db57a51d54bd1f87f8755b3d68604156a35b045b"
  depends_on "rv-portable-openssl@3.5" => :build
end
