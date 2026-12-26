require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT3310 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.10.tar.gz"
  sha256 "b555baa467a306cfc8e6c6ed24d0d27b27e9a1bed1d91d95509859eac6b0e928"
  depends_on "rv-portable-openssl@3.5" => :build
end
