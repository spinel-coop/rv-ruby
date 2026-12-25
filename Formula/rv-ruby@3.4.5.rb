require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT345 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.5.tar.gz"
  sha256 "1d88d8a27b442fdde4aa06dc99e86b0bbf0b288963d8433112dd5fac798fd5ee"
  depends_on "rv-portable-openssl@3.5" => :build
end
