require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT3412 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.12.tar.gz"
  sha256 "5e5d85ad93b0adcccbad47733680f4892bd0078e3342437f7babce01c1872479"
  depends_on "rv-portable-openssl" => :build
end
