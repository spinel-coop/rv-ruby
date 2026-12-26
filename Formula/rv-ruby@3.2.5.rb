require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT325 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.5.tar.gz"
  sha256 "ef0610b498f60fb5cfd77b51adb3c10f4ca8ed9a17cb87c61e5bea314ac34a16"
  depends_on "rv-portable-openssl@3.5" => :build
end
