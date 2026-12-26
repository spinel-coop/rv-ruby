require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT349 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.9.tar.gz"
  sha256 "7bb4d4f5e807cc27251d14d9d6086d182c5b25875191e44ab15b709cd7a7dd9c"
  depends_on "rv-portable-openssl@3.5" => :build
end
