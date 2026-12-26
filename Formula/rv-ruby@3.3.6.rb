require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT336 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.6.tar.gz"
  sha256 "8dc48fffaf270f86f1019053f28e51e4da4cce32a36760a0603a9aee67d7fd8d"
  depends_on "rv-portable-openssl@3.5" => :build
end
