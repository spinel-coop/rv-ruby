require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT344 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.4.tar.gz"
  sha256 "a0597bfdf312e010efd1effaa8d7f1d7833146fdc17950caa8158ffa3dcbfa85"
  depends_on "rv-portable-openssl@3.5" => :build
end
