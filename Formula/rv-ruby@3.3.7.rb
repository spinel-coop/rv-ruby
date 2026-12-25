require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT337 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.7.tar.gz"
  sha256 "9c37c3b12288c7aec20ca121ce76845be5bb5d77662a24919651aaf1d12c8628"
  depends_on "rv-portable-openssl@3.5" => :build
end
