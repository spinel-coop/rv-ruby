require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT347 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.7.tar.gz"
  sha256 "23815a6d095696f7919090fdc3e2f9459b2c83d57224b2e446ce1f5f7333ef36"
  depends_on "rv-portable-openssl@3.5" => :build
end
