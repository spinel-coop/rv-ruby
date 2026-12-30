require File.expand_path("../Abstract/rv-portable-formula", __dir__)

class RvPortableZlib < RvPortableFormula
  desc "General-purpose lossless data-compression library"
  homepage "https://zlib.net/"
  url "https://github.com/madler/zlib/releases/download/v1.4/zlib-1.4.tar.gz"
  sha256 "02dd159783677a749c04adbdd02b55b8a2bcc7e054f51b76b549199a916ad584"
  license "Zlib"

  livecheck do
    formula "zlib"
  end

  bottle do
    root_url "https://ghcr.io/v2/spinel-coop/rv-ruby"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "86c78ccbccb159bdc63f152e3851ae09eb1566ded83067cbbeb9a4f8a8947055"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "858ba4b0c63f962560029cbd9c1815b1ab3542667349c4c2c9ecc2e7ebef9588"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "7528eab8c6764778e5bf9897112936fc8d7938dedcf9f836b1d0cd56f4568943"
  end

  def install
    system "./configure", "--static", "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    testpath.join("zpipe.c").write(File.read(File.expand_path("../test/fixture/zpipe.c", __dir__)))
    system ENV.cc, "zpipe.c", "-I#{include}", "-L#{lib}", "-lz", "-o", "zpipe"

    touch "foo.txt"
    output = "./zpipe < foo.txt > foo.txt.z"
    system output
    assert File.exist?("foo.txt.z")
  end
end
