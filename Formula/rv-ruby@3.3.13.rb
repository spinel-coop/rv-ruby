require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT3313 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.13.tar.gz"
  sha256 "4cae72e971bd1cdb20ca87d299111182417c5276c162de8ead0ab0531426cd61"
  depends_on "rv-portable-openssl" => :build
end
