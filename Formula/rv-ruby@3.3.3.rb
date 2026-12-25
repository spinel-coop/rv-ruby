require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT333 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.3.tar.gz"
  sha256 "83c05b2177ee9c335b631b29b8c077b4770166d02fa527f3a9f6a40d13f3cce2"
  depends_on "rv-portable-openssl@3.5" => :build
end
