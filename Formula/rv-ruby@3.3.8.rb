require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT338 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.8.tar.gz"
  sha256 "5ae28a87a59a3e4ad66bc2931d232dbab953d0aa8f6baf3bc4f8f80977c89cab"
  depends_on "rv-portable-openssl@3.5" => :build
end
