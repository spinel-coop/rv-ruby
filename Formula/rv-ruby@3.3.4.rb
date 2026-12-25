require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT334 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.4.tar.gz"
  sha256 "fe6a30f97d54e029768f2ddf4923699c416cdbc3a6e96db3e2d5716c7db96a34"
  depends_on "rv-portable-openssl@3.5" => :build
end
