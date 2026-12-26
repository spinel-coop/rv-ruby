require File.expand_path("../Abstract/rv-ruby-32", __dir__)

class RvRubyAT329 < RvRuby32
  url "https://cache.ruby-lang.org/pub/ruby/3.2/ruby-3.2.9.tar.gz"
  sha256 "abbad98db9aeb152773b0d35868e50003b8c467f3d06152577c4dfed9d88ed2a"
  depends_on "rv-portable-openssl@3.5" => :build
end
