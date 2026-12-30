require File.expand_path("../Abstract/rv-portable-formula", __dir__)

class RvPortableLibedit < RvPortableFormula
  desc "BSD-style licensed readline alternative"
  homepage "https://thrysoee.dk/editline/"
  url "https://thrysoee.dk/editline/libedit-20221009-3.1.tar.gz"
  version "20221009-3.1"
  sha256 "b7b135a5112ce4344c9ac3dff57cc057b2b0e1b912619a36cf1d13fce8e88626"
  license "BSD-3-Clause"

  bottle do
    root_url "https://ghcr.io/v2/spinel-coop/rv-ruby"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c598b19a299ce20ff9d6fad777adc4fa745ff95ee33103927c96a01e130d22e2"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "f3c60431f2b55a4015ba0e2d38181fcdce293fbd93b7c6d5c640be77f8e1b763"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "b1b50852db4b6bcec71ebfb93748edececb7751f6f270c9b8d620460939a51c7"
  end

  on_linux do
    depends_on "rv-portable-ncurses" => :build
  end

  def install
    system "./configure",
      *std_configure_args,
      "--enable-static",
      "--disable-shared",
      "--disable-examples"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~EOS
      #include <stdio.h>
      #include <histedit.h>
      int main(int argc, char *argv[]) {
        EditLine *el = el_init(argv[0], stdin, stdout, stderr);
        return (el == NULL);
      }
    EOS
    glibc = (OS.linux? && Hardware::CPU.intel?) ? ["-L#{Formula["glibc@2.13"].opt_lib}"] : []
    ncurses = OS.linux? ? ["-L#{Formula["rv-portable-ncurses"].opt_lib}", "-lncurses"] : ["-lncurses"]
    system ENV.cc, "test.c", "-o", "test", *glibc, "-L#{lib}", "-ledit", "-I#{include}", *ncurses
    system "./test"
  end
end
