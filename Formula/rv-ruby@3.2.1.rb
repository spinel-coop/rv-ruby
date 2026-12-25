require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT321 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.1.tar.xz"
  sha256 "746c8661ae25449cbdc5297d1092702e93e66f365a75fecb740d4f292ced630c"
  depends_on "rv-portable-openssl@3.5" => :build
end
