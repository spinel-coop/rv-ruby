require File.expand_path("../Abstract/rv-ruby-34", __dir__)

class RvRubyAT343 < RvRuby34
  url "https://cache.ruby-lang.org/pub/ruby/3.4/ruby-3.4.3.tar.gz"
  sha256 "55a4cd1dcbe5ca27cf65e89a935a482c2bb2284832939266551c0ec68b437f46"
  depends_on "rv-portable-openssl@3.5" => :build
end
