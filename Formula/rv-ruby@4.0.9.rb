require File.expand_path("../Abstract/rv-ruby-40", __dir__)

class RvRubyAT409 < RvRuby40
  url "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.9.tar.gz"
  sha256 "c35350682ff050b79702d57ade4516e7336063f510155d19fb2fb5b3f3909511"
  depends_on "rv-portable-openssl" => :build
end
