# frozen_string_literal: true

require "abstract_command"
require "development_tools"
require "dependency"
require "system_command"

module Homebrew
  module Cmd
    class RvPackageCmd < AbstractCommand
      # Homebrew/brew#15069d12a0 removed Kernel#safe_system in favour of this mixin
      include SystemCommand::Helpers if defined?(SystemCommand::Helpers)

      cmd_args do
        usage_banner <<~EOS
          `rv-package` <formulae>

          Build and package rv formulae.
        EOS
        switch "--no-uninstall-deps",
               description: "Don't uninstall all dependencies of portable formulae before testing."
        switch "-v", "--verbose",
               description: "Pass `--verbose` to `brew` commands."
        switch "--without-yjit",
               description: "Build Ruby without YJIT included."
        switch "--with-sanitizers",
               description: "Build Ruby with AddressSanitizer and UndefinedBehaviorSanitizer. " \
                            "Packages are named `ruby-<version>.<platform>.asan_ubsan.tar.gz`."
        named_args :formula, min: 1
      end

      def prune
        if defined?(Dependable::PRUNE)
          Dependable::PRUNE
        else
          Dependency.prune
        end
      end

      def keep_but_prune_recursive_deps
        if defined?(Dependable::KEEP_BUT_PRUNE_RECURSIVE_DEPS)
          Dependable::KEEP_BUT_PRUNE_RECURSIVE_DEPS
        else
          Dependency.keep_but_prune_recursive_deps
        end
      end

      def run
        ENV["HOMEBREW_DEVELOPER"] = "1"
        rustup_home = ENV.fetch("HOMEBREW_RUSTUP_HOME") { (HOMEBREW_TEMP/"rustup").to_s }
        ENV["HOMEBREW_RUSTUP_HOME"] = ENV["RUSTUP_HOME"] = rustup_home

        # Keep llvm etc installed for use during ASAN builds
        ENV["HOMEBREW_NO_AUTOREMOVE"] = "1" if args.with_sanitizers?

        verbose = []
        verbose << "--verbose" if args.verbose?
        verbose << "--debug" if args.debug?

        flags = []
        flags << "--without-yjit" if args.without_yjit?
        flags << "--with-sanitizers" if args.with_sanitizers?

        # If test-bot cleanup is performed and auto-updates are disabled, this might not already be installed.
        unless DevelopmentTools.curl_handles_most_https_certificates?
          safe_system HOMEBREW_BREW_FILE, "install", "ca-certificates"
        end

        args.named.each do |name|
          flags << "--HEAD" unless name.include?("@")

          begin
            deps = Dependency.expand(Formula[name], cache_key: "rv-package-#{name}") do |_dependent, dep|
              next prune if dep.test? || dep.optional?
              next prune if dep.name == "rustup" && args.without_yjit?

              keep_but_prune_recursive_deps
            end.map(&:name)

            # Install the direct dependencies from bottles where available, to save compilation time.
            safe_system HOMEBREW_BREW_FILE, "install", *verbose, *deps if deps.any?
            # Read the install receipts while the dependencies are still installed.
            poured, compiled = deps.partition { |dep| poured_from_bottle?(dep) }
            puts "Poured deps: #{poured.inspect}"
            puts "Compiled deps: #{compiled.inspect}"

            # Build the main bottle
            safe_system HOMEBREW_BREW_FILE, "install", "--build-bottle", *flags, *verbose, name
            # Uninstall the dependencies we linked in
            unless args.no_uninstall_deps? || deps.empty?
              safe_system HOMEBREW_BREW_FILE, "uninstall", "--force", "--ignore-dependencies", *verbose, *deps
            end

            # On Ubuntu for ARM, the permissions are somehow wrong and `brew test` dies
            if File.exist? File.join(HOMEBREW_PREFIX, "Homebrew/Library/Homebrew/vendor/bundle")
              safe_system "bash", "-c", "chmod -R +t $(brew --prefix)/Homebrew/Library/Homebrew/vendor/bundle"
              safe_system HOMEBREW_BREW_FILE, "install-bundler-gems"
            end

            # Test the static binary we just built, now that the separate deps have been deleted
            safe_system HOMEBREW_BREW_FILE, "test", *verbose, name
            puts "Linkage information:"
            safe_system HOMEBREW_BREW_FILE, "linkage", *verbose, name
            bottle_args = %w[
              --skip-relocation
              --no-rebuild
            ]
            safe_system HOMEBREW_BREW_FILE, "bottle", *verbose, *bottle_args, name

            rename_bottles name, args.without_yjit?, args.with_sanitizers?
          rescue => e
            ofail e
          end
        end
      end

      def poured_from_bottle?(dep)
        Formula[dep].any_installed_keg&.tab&.poured_from_bottle == true
      end

      def rename_bottles(name, disable_yjit, sanitizers)
        variants = []
        variants << "no_yjit" if disable_yjit
        variants << "asan_ubsan" if sanitizers
        # Sorted so a combination of variants always produces the same asset name.
        variants.sort!
        variant_tag = [nil, *variants, nil].join(".")

        Dir.glob("#{name}*").each do |f|
          r = f.gsub("#{name}--", "ruby-")
          r = r.gsub(/-HEAD-[a-f0-9]+/, "-dev")
          r = r.gsub(".sequoia.", ".ventura.")
          r = r.gsub(".arm64_sequoia.", ".arm64_sonoma.")
          r = r.gsub(".bottle.", variant_tag)
          FileUtils.mv f, r
        end
      end
    end
  end
end
