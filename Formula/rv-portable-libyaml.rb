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
    rebuild 2
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "b817696e906d12d346248a226483741e136c96a9c3734bb311968f90cfd4dcaa"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "dd5c4fbf18826c4b2678b0e7c8f817a4ec20649d82a557b461bb3ca85d6d0e44"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "d7667576198942e3eee2c1b8e293739dc0b2f3d3e86c8567f10545549d56b7e9"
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
