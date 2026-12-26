require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT406 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.6.tar.gz"
  sha256 "837d299e8f7ddf2be31a229a7a7e019d354979825117989acb3b32b1a9be262a"
  depends_on "rv-portable-openssl" => :build
end
