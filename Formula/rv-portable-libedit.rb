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
    rebuild 2
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "0968ee043963954a47af11886de5c32d5f24658d87cf54e9234e0f6d6689d723"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "6c50224b7c7e8031b5e3d2d537a6e364010d93f8084092cee21c86ddb4821515"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "afd6a7bd52abdde14b8e735ae618fe49f06cf1ebe8b38eb385bf537a6521d5a1"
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
