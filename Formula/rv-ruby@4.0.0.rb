require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT400 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.0.tar.gz"
  sha256 "2e8389c8c072cb658c93a1372732d9eac84082c88b065750db1e52a5ac630271"
  depends_on "rv-portable-openssl@3.5" => :build
end
