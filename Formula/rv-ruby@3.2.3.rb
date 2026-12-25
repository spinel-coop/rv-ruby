require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT323 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.3.tar.gz"
  sha256 "af7f1757d9ddb630345988139211f1fd570ff5ba830def1cc7c468ae9b65c9ba"
  depends_on "rv-portable-openssl@3.5" => :build
end
