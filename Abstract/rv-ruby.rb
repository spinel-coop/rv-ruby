# typed: strict
# frozen_string_literal: true

require File.expand_path("../Abstract/rv-portable-formula", __dir__)
require File.expand_path("../Abstract/rv-ruby-sanitizers", __dir__)

# on macOS, Ruby builds require a BASERUBY already available on the system with
# the same version. I wasn't able to get the Homebrew formula for ruby working
# for this case, so we are stuck relying on ruby/setup-ruby for now.  If you're
# trying to build outside GHA, you probably need to set HOMEBREW_BASERUBY to the
# absolute path of a ruby binary for this to work.
class RvRuby < Formula
  def self.inherited(subclass)
    subclass.class_eval do
      super

      desc "Powerful, clean, object-oriented scripting language"
      homepage "https://www.ruby-lang.org/"
      license "Ruby"

      # This regex restricts matching to versions other than X.Y.0.
      livecheck do
        url "https://www.ruby-lang.org/en/downloads/releases/"
        regex(/href=.*?ruby[._-]v?(\d+\.\d+\.(?:(?!0)\d+)(?:\.\d+)*)\.t/i)
      end

      keg_only "portable formulae are keg-only"

      option "without-yjit", "Build Ruby without YJIT (required for glibc < 2.35)"
      option "without-zjit", "Build Ruby without ZJIT (required for rustc < 1.85)"
      option "with-sanitizers", "Build Ruby with AddressSanitizer and UndefinedBehaviorSanitizer"

      depends_on "llvm" => :build if build.with? "sanitizers"
      depends_on "rustup" => :build unless build.without?("yjit") && build.without?("zjit")
      depends_on "pkgconf" => :build
      depends_on "rv-portable-openssl" => :build
      depends_on "rv-portable-libyaml" => :build

      skip_clean "lib/ruby/gems"

      on_linux do
        depends_on "rv-portable-libffi" => :build
        depends_on "rv-portable-libxcrypt" => :build
        depends_on "rv-portable-zlib" => :build

        if build.without?("yjit") && build.without?("zjit")
          on_intel do
            depends_on "glibc@2.13" => :build
          end
          on_arm do
            depends_on "glibc@2.17" => :build
          end
          depends_on "linux-headers@4.4" => :build
        end
      end

      resource "msgpack" do
        url "https://rubygems.org/downloads/msgpack-1.8.3.gem"
        sha256 "8bda4a6428d3244e50d6bd55854d354edbada88a4e1f4f5731a39a0f86bee6a1"

        livecheck do
          url "https://rubygems.org/api/v1/versions/msgpack.json"
          strategy :json do |json|
            json.first["number"]
          end
        end
      end

      resource "bootsnap" do
        url "https://rubygems.org/downloads/bootsnap-1.24.6.gem"
        sha256 "c60bab88c70332290f0a2636a288f675299eb4f804a02a3c085b42eca9da164a"

        livecheck do
          url "https://rubygems.org/api/v1/versions/bootsnap.json"
          strategy :json do |json|
            json.first["number"]
          end
        end
      end

      prepend RvPortableFormulaMixin
      include RvRubySanitizers
    end
  end

  def install
    # share RUSTUP_HOME across installs if provided
    ENV["RUSTUP_HOME"] = ENV["HOMEBREW_RUSTUP_HOME"] if ENV.key?("HOMEBREW_RUSTUP_HOME")
    if build.with? "zjit"
      ENV["RUSTUP_TOOLCHAIN"] = "1.85"
      system "rustup", "install", "1.85", "--profile", "minimal"
    elsif build.with? "yjit"
      ENV["RUSTUP_TOOLCHAIN"] = "1.58"
      system "rustup", "install", "1.58", "--profile", "minimal"
    end

    bundled_gems = File.foreach("gems/bundled_gems").reject do |line|
      line.blank? || line.start_with?("#") || line.include?("win32")
    end
    resources.each do |resource|
      resource.stage "gems"
      bundled_gems << "#{resource.name} #{resource.version}\n"
    end
    File.write("gems/bundled_gems", bundled_gems.join)

    dep_names = deps.map(&:name)
    libyaml = Formula["rv-portable-libyaml"]
    openssl = Formula[dep_names.find { |name| name.start_with?("rv-portable-openssl") }]

    args = %W[
      --prefix=#{prefix}
      --with-baseruby=#{RbConfig.ruby}
      --enable-load-relative
      --with-out-ext=win32,win32ole
      --without-gmp
      --disable-install-doc
      --disable-install-rdoc
      --disable-dependency-tracking
    ]

    args += %w[--enable-yjit] unless build.without? "yjit"
    args += %w[--enable-zjit] unless build.without? "zjit"
    args += sanitizer_configure_args if build.with? "sanitizers"

    # We don't specify OpenSSL as we want it to use the pkg-config, which `--with-openssl-dir` will disable
    args += %W[
      --with-libyaml-dir=#{libyaml.opt_prefix}
    ]

    if OS.linux?
      libffi = Formula["rv-portable-libffi"]
      libxcrypt = Formula["rv-portable-libxcrypt"]
      zlib = Formula["rv-portable-zlib"]

      ENV["XCFLAGS"] = "-I#{libxcrypt.opt_include}"
      ENV["XLDFLAGS"] = "-L#{libxcrypt.opt_lib}"

      args += %W[
        --with-libffi-dir=#{libffi.opt_prefix}
        --with-zlib-dir=#{zlib.opt_prefix}
      ]

      # Ensure compatibility with older Ubuntu when built with Ubuntu 22.04
      args << "MKDIR_P=/bin/mkdir -p"

      # Don't make libruby link to zlib as it means all extensions will require it
      # It's also not used with the older glibc we use anyway
      args << "ac_cv_lib_z_uncompress=no"

      if build.with?("yjit") || build.with?("zjit")
        # Prepend newer kernel headers for ruby/ruby@bcdf643aae, merged 2026-12-10
        #   [Feature #22726] Use `stx_mnt_id` in `statx` on Linux
        roots = [Pathname.new("/usr/include"), *Pathname.glob("/usr/include/*-linux-gnu")]
        kernel_headers = buildpath/"kernel-headers"
        mkdir_p kernel_headers
        %w[linux asm asm-generic].each do |dir|
          source = roots.map { |root| root/dir }.find(&:exist?)
          ln_sf source, kernel_headers/dir if source
        end
        ENV.prepend_path "HOMEBREW_INCLUDE_PATHS", kernel_headers
      end
    end

    # Append flags rather than override
    ENV["cflags"] = ENV.delete("CFLAGS")
    ENV["cppflags"] = ENV.delete("CPPFLAGS")
    ENV["cxxflags"] = ENV.delete("CXXFLAGS")
    append_sanitizer_flags if build.with? "sanitizers"

    system "./configure", *args
    system "make", "extract-gems"
    system "make"

    # Add a helper load path file so bundled gems can be easily used (used by brew's standalone/init.rb)
    system "make", "ruby.pc"
    pc_file = Dir.glob("ruby-*.pc").first
    arch = Utils.safe_popen_read("pkg-config", "--variable=arch", "./#{pc_file}").chomp
    mkdir_p "lib/#{arch}"
    File.open("lib/#{arch}/portable_ruby_gems.rb", "w") do |file|
      (Dir["extensions/*/*/*", base: ".bundle"] + Dir["gems/*/lib", base: ".bundle"]).each do |require_path|
        file.write <<~RUBY
          $:.unshift "\#{RbConfig::CONFIG["rubylibprefix"]}/gems/\#{RbConfig::CONFIG["ruby_version"]}/#{require_path}"
        RUBY
      end
    end

    system "make", "install"

    abi_version = `#{bin}/ruby -rrbconfig -e 'print RbConfig::CONFIG["ruby_version"]'`
    abi_arch = `#{bin}/ruby -rrbconfig -e 'print RbConfig::CONFIG["arch"]'`

    if OS.linux?
      # Don't restrict to a specific GCC compiler binary we used (e.g. gcc-5).
      # Sanitizer builds use clang, and fix_sanitizer_rbconfig handles them instead.
      unless build.with? "sanitizers"
        inreplace lib/"ruby/#{abi_version}/#{abi_arch}/rbconfig.rb" do |s|
          # Change e.g. `CONFIG["AR"] = "gcc-ar-11"` or "gcc-ar" to `CONFIG["AR"] = "ar"`.
          s.gsub!(/(CONFIG\[".+"\] = )"gcc-(\w+)(-\d+)?"/, '\\1"\\2"')
          # Change other instances of e.g. "gcc" to be generic
          s.gsub!(ENV.cxx, "c++")
          s.gsub!(ENV.cc, "cc")
          # C++ compiler might have been disabled because we break it with glibc@* builds
          s.sub!(/(CONFIG\["CXX"\] = )"false"/, '\\1"c++"') if build.without?("yjit") && build.without?("zjit")
        end
      end

      # Ship libcrypt.a so that building native gems doesn't need system libcrypt installed.
      cp libxcrypt.lib/"libcrypt.a", lib/"libcrypt.a"
    end

    if build.with? "sanitizers"
      fix_sanitizer_rbconfig lib/"ruby/#{abi_version}/#{abi_arch}/rbconfig.rb"
      bundle_sanitizer_runtime
    end

    libexec.mkpath
    cp openssl.libexec/"etc/openssl/cert.pem", libexec/"cert.pem"
    openssl_rb = lib/"ruby/#{abi_version}/openssl.rb"
    inreplace openssl_rb, "require 'openssl.so'", <<~EOS.chomp
      ENV["PORTABLE_RUBY_SSL_CERT_FILE"] = ENV["SSL_CERT_FILE"] || File.expand_path("../../libexec/cert.pem", RbConfig.ruby)
      \\0
    EOS
  end

  def test
    cp_r Dir["#{prefix}/*"], testpath
    ENV["PATH"] = "/usr/bin:/bin"
    # Some extconf.rb files prefer ENV["CC"] over RbConfig, but sanitizer CFLAGS are clang-specific.
    if build.with? "sanitizers"
      ENV.delete "CC"
      ENV.delete "CXX"
    end
    ruby = (testpath/"bin/ruby").realpath
    unless /head/i.match?(version.to_s)
      assert_equal version.to_s.split("-").first, shell_output("#{ruby} -e 'puts RUBY_VERSION'").chomp
    end
    assert_equal ruby.to_s, shell_output("#{ruby} -e 'puts RbConfig.ruby'").chomp
    assert_equal "3632233996",
                 shell_output("#{ruby} -rzlib -e 'puts Zlib.crc32(\"test\")'").chomp
    assert_equal " \t\n`><=;|&{(",
                 shell_output("#{ruby} -rreadline -e 'puts Readline.basic_word_break_characters'").chomp
    assert_equal '{"a" => "b"}',
                 shell_output("#{ruby} -ryaml -e 'puts YAML.load(\"a: b\")'").chomp
    assert_equal "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
                 shell_output("#{ruby} -ropenssl -e 'puts OpenSSL::Digest::SHA256.hexdigest(\"\")'").chomp
    assert_match "200",
                 shell_output("#{ruby} -ropen-uri -e 'URI.open(\"https://example.com\") { |f| puts f.status.first }'").chomp
    system ruby, "-rrbconfig", "-e", <<~EOS
      Gem.discover_gems_on_require = false
      require "portable_ruby_gems"
      require "debug"
      require "fiddle"
      require "bootsnap"
    EOS
    system testpath/"bin/gem", "environment"
    system testpath/"bin/bundle", "init"
    # install gem with native components
    system testpath/"bin/gem", "install", "byebug"
    assert_match "byebug",
                 shell_output("#{testpath}/bin/byebug --version")

    super
  end
end
