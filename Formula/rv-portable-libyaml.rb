require File.expand_path("../Abstract/rv-portable-formula", __dir__)

class RvPortableLibyaml < RvPortableFormula
  desc "YAML Parser"
  homepage "https://github.com/yaml/libyaml"
  url "https://github.com/yaml/libyaml/releases/download/0.2.7/yaml-0.2.7.tar.gz"
  sha256 "0c39256b8be0fc689f5c7bfdea1bc9f3fb1fd648468fd3cc6fd375e09ffb6f13"
  license "MIT"

  livecheck do
    formula "libyaml"
  end

  bottle do
    root_url "https://ghcr.io/v2/spinel-coop/rv-ruby"
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "c1688b64720b6911f30ed7720385c1bac1c66970c761d9506e9347d98beaf537"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "26ec41e693d9b82f5044972835349ca9ab4aecf45198a5249226af83b6ab8b54"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "bf54ca3313cf85fb33b61ad6d4d0908ecd7be17ac32e6857985df3f7527fe287"
  end

  def install
    system "./configure", *portable_configure_args,
                          "--disable-dependency-tracking",
                          "--prefix=#{prefix}",
                          "--enable-static",
                          "--disable-shared"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~EOS
      #include <yaml.h>

      int main()
      {
        yaml_parser_t parser;
        yaml_parser_initialize(&parser);
        yaml_parser_delete(&parser);
        return 0;
      }
    EOS
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lyaml", "-o", "test"
    system "./test"
  end
end
