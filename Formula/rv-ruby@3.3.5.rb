require File.expand_path("../Abstract/rv-ruby-33", __dir__)

class RvRubyAT335 < RvRuby33
  url "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-3.3.5.tar.gz"
  sha256 "3781a3504222c2f26cb4b9eb9c1a12dbf4944d366ce24a9ff8cf99ecbce75196"
  depends_on "rv-portable-openssl@3.5" => :build

  def install
    super

    bin.glob("*.lock").each(&:rmtree)
  end
end
