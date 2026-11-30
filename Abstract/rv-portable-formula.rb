# frozen_string_literal: true

module RvPortableFormulaMixin
  if OS.mac?
    if Hardware::CPU.arm?
      TARGET_MACOS = :big_sur
      TARGET_DARWIN_VERSION = Version.new("20.1.0").freeze
      # Published as `arm64_sonoma`, which is what rv downloads on Apple Silicon.
      DEPLOYMENT_TARGET = "14.0"
    else
      TARGET_MACOS = :catalina
      TARGET_DARWIN_VERSION = Version.new("19.0.0").freeze
      DEPLOYMENT_TARGET = nil
    end

    CROSS_COMPILING = OS.kernel_version.major != TARGET_DARWIN_VERSION.major
  end

  def portable_configure_args
    # Allow cross-compile between Darwin versions
    if OS.mac? && CROSS_COMPILING
      cpu = if Hardware::CPU.arm?
        "aarch64"
      else
        "x86_64"
      end
      %W[
        --build=#{cpu}-apple-darwin#{OS.kernel_version}
        --host=#{cpu}-apple-darwin#{TARGET_DARWIN_VERSION}
      ]
    else
      []
    end
  end

  def install
    if OS.mac?
      if OS::Mac.version > TARGET_MACOS
        target_macos_humanized = TARGET_MACOS.to_s.tr("_", " ").split.map(&:capitalize).join(" ")

        opoo <<~EOS
          You are building portable formula on #{OS::Mac.version}.
          As result, formula won't be able to work on older macOS versions.
          It's recommended to build this formula on macOS #{target_macos_humanized}
          (the oldest version that can run Homebrew).
        EOS
      end

      # Always prefer to linking to portable libs.
      ENV.append "LDFLAGS", "-Wl,-search_paths_first"

      ENV["MACOSX_DEPLOYMENT_TARGET"] = DEPLOYMENT_TARGET if DEPLOYMENT_TARGET
    elsif OS.linux?
      # reset Linuxbrew env, because we want to build formula against
      # libraries offered by system (CentOS docker) rather than Linuxbrew.
      ENV.delete "LDFLAGS"
      ENV.delete "LIBRARY_PATH"
      ENV.delete "LD_RUN_PATH"
      ENV.delete "LD_LIBRARY_PATH"
      ENV.delete "TERMINFO_DIRS"
      ENV.delete "HOMEBREW_RPATH_PATHS"
      ENV.delete "HOMEBREW_DYNAMIC_LINKER"

      # https://github.com/Homebrew/homebrew-portable-ruby/issues/118
      ENV.append_to_cflags "-fPIC"
    end

    super
  end

  def test
    %x{#{HOMEBREW_BREW_FILE} help trust >/dev/null 2>&1 && #{HOMEBREW_BREW_FILE} trust --formula #{full_name}}
    linkage = shell_output("#{HOMEBREW_BREW_FILE} linkage #{full_name}")
    homebrew_libraries = linkage[/^Homebrew libraries:\n((?:  .*\n)*)/, 1].to_s.lines.map(&:strip)
    # Libraries shipped inside our own keg (e.g. the ASan runtime) keep it self-contained.
    assert_empty homebrew_libraries.reject { |library| library.start_with?("#{rack}/") }

    if OS.mac? && DEPLOYMENT_TARGET
      target = Version.new(DEPLOYMENT_TARGET)
      prefix.glob("**/*").each do |file|
        next if file.symlink? || !file.file?
        next if !file.mach_o_executable? && !file.dylib? && !file.mach_o_bundle?

        minos = shell_output("xcrun vtool -show-build #{file}")[/^\s*(?:minos|version) (\d\S*)/, 1]
        assert minos && Version.new(minos) <= target, "#{file} requires macOS #{minos}, expected <= #{target}"
      end
    end

    super
  end
end

class RvPortableFormula < Formula
  desc "Abstract portable formula"
  homepage "https://github.com/Homebrew/homebrew-portable-ruby"

  def self.inherited(subclass)
    subclass.class_eval do
      super

      keg_only "portable formulae are keg-only"

      on_linux do
        on_intel do
          depends_on "glibc@2.13" => :build
        end
        on_arm do
          depends_on "glibc@2.17" => :build
        end
        depends_on "linux-headers@4.4" => :build
      end

      prepend RvPortableFormulaMixin
    end
  end
end
