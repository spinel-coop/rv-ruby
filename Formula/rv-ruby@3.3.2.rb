require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT332 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.2.tar.gz"
  sha256 "3be1d100ebf2a0ce60c2cd8d22cd9db4d64b3e04a1943be2c4ff7b520f2bcb5b"
  depends_on "rv-portable-openssl@3.5" => :build
end
