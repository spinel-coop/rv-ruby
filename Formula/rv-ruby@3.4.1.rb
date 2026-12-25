require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT341 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.1.tar.gz"
  sha256 "3d385e5d22d368b064c817a13ed8e3cc3f71a7705d7ed1bae78013c33aa7c87f"
  depends_on "rv-portable-openssl@3.5" => :build
end
