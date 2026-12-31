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
    rebuild 2
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f37e2069996417cf8c8f3064fb76bbdef78d2ca51ec644b43b5f1cb31177d0f4"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d2be49cef10d6eea281e079f9c08f4412f12d526b4f273a7193caba9da8e9030"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "df9af48be4709982fd6d1f1c9a2682b99d41e9d9988d3c91c50fc4297cff700a"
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
