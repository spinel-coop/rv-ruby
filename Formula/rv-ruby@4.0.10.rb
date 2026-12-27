require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT4010 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.10.tar.gz"
  sha256 "b53eef3371fa5d3e3b74340edcd015f06d5d8853968d4e539a5264fce41ed9f1"
  depends_on "rv-portable-openssl" => :build
end
