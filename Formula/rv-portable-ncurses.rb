require File.expand_path("../Abstract/rv-portable-formula", __dir__)

class RvPortableNcurses < RvPortableFormula
  desc "Text-based UI library"
  homepage "https://invisible-island.net/ncurses/announce.html"
  url "https://ftp.gnu.org/gnu/ncurses/ncurses-6.6.tar.gz"
  mirror "https://invisible-mirror.net/archives/ncurses/ncurses-6.6.tar.gz"
  mirror "https://ftpmirror.gnu.org/ncurses/ncurses-6.6.tar.gz"
  sha256 "355b4cbbed880b0381a04c46617b7656e362585d52e9cf84a67e2009b749ff11"
  license "MIT"

  bottle do
    root_url "https://ghcr.io/v2/spinel-coop/rv-ruby"
    rebuild 1
    sha256 arm64_sequoia: "10ebd6f3cf0ff15fafc16e5b74635441e50760a51874a3c0c17774e8fbb4901f"
    sha256 arm64_linux:   "f24cd63b9636607e48e121f8a017af80bd83da0f95f2819373b62079c1903e9e"
    sha256 x86_64_linux:  "a1ff508b4cec14e5246402dd5e6186a1166dd1a7539df8d475fd52b4de191edc"
  end

  depends_on "pkg-config" => :build

  def install
    # Workaround for
    # macOS: mkdir: /usr/lib/pkgconfig:/opt/homebrew/Library/Homebrew/os/mac/pkgconfig/12: Operation not permitted
    # Linux: configure: error: expected a pathname, not ""
    (lib/"pkgconfig").mkpath

    system "./configure",
      "--disable-dependency-tracking",
      "--prefix=#{prefix}",
      "--enable-static",
      "--disable-shared",
      "--without-cxx-binding",
      "--enable-pc-files",
      "--with-pkg-config-libdir=#{lib}/pkgconfig",
      "--enable-sigwinch",
      "--enable-symlinks",
      "--enable-widec",
      "--with-gpm=no",
      "--without-ada"
    system "make", "install"
    make_libncurses_symlinks
  end

  def make_libncurses_symlinks
    major = version.major.to_s

    %w[form menu ncurses panel].each do |name|
      lib.install_symlink "lib#{name}w.a" => "lib#{name}.a"
      lib.install_symlink "lib#{name}w_g.a" => "lib#{name}_g.a"
    end

    lib.install_symlink "libncurses.a" => "libcurses.a"

    (lib/"pkgconfig").install_symlink "ncursesw.pc" => "ncurses.pc"

    bin.install_symlink "ncursesw#{major}-config" => "ncurses#{major}-config"

    include.install_symlink "ncursesw" => "ncurses"
    include.install_symlink [
      "ncursesw/curses.h", "ncursesw/form.h", "ncursesw/ncurses.h",
      "ncursesw/panel.h", "ncursesw/term.h", "ncursesw/termcap.h"
    ]
  end

  test do
    cp_r Dir["#{prefix}/*"], testpath
    system testpath/"bin/tput", "cols"

    (testpath/"test.c").write <<~EOS
      #include <ncursesw/curses.h>
      #include <term.h>
      int main()
      {
        tgetnum("");
        return 0;
      }
    EOS
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lncurses", "-o", "test"
    system "./test"
  end
end
