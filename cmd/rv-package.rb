# typed: strict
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

      sig { override.void }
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
            # Install build deps (but not static-linked deps) from bottles, to save compilation time
            static_deps = /portable-/
            deps = Dependency.expand(Formula[name], cache_key: "rv-package-#{name}") do |_dependent, dep|
              next prune if dep.test? || dep.optional?
              next prune if dep.name == "rustup" && args.without_yjit?

              next if static_deps.match?(dep.name)

              keep_but_prune_recursive_deps
            end.map(&:name)

            deps, bottled_deps = deps.partition { |dep| static_deps.match?(dep) }
            puts "Bottled deps: #{bottled_deps.inspect}"
            puts "Compiled deps: #{deps.inspect}"

            quiet_system HOMEBREW_BREW_FILE, "install", *verbose, *bottled_deps if bottled_deps.any?

            # Build bottles for all other dependencies.
            safe_system HOMEBREW_BREW_FILE, "install", "--build-bottle", *verbose, *deps if deps.any?
            # Build the main bottle
            safe_system HOMEBREW_BREW_FILE, "install", "--build-bottle", *flags, *verbose, name
            # Uninstall the dependencies we linked in
            unless args.no_uninstall_deps? || deps.empty?
              safe_system HOMEBREW_BREW_FILE, "uninstall", "--force", "--ignore-dependencies", *verbose, *deps
            end

            # On Ubuntu for ARM, the permissions are somehow wrong and `brew test` dies
            if File.exist? File.join(HOMEBREW_PREFIX, "Homebrew/Library/Homebrew/vendor/bundle")
              safe_system "bash", "-c", 'chmod -R +t $(brew --prefix)/Homebrew/Library/Homebrew/vendor/bundle'
              safe_system HOMEBREW_BREW_FILE, "install-bundler-gems"
            end

            # Test the static binary we just built, now that the separate deps have been deleted
            safe_system HOMEBREW_BREW_FILE, "test", *verbose, name
            puts "Linkage information:"
            safe_system HOMEBREW_BREW_FILE, "linkage", *verbose, name
            bottle_args = %w[
              --skip-relocation
              --root-url=https://ghcr.io/v2/spinel-coop/rv-ruby
              --json
              --no-rebuild
            ]
            safe_system HOMEBREW_BREW_FILE, "bottle", *verbose, *bottle_args, name

            rename_bottles name, args.without_yjit?, args.with_sanitizers?
          rescue => e
            ofail e
          end
        end
      end

      def rename_bottles(name, disable_yjit, sanitizers)
        variants = []
        variants << "no_yjit" if disable_yjit
        variants << "asan_ubsan" if sanitizers
        # Sorted so a combination of variants always produces the same asset name.
        variants.sort!
        variant_tag = [nil, *variants, nil].join(".")

        Dir.glob("*.bottle.json").each do |j|
          commit = j.match(/-HEAD-([a-f0-9]+)/){|m|m[1]}

          json = File.read j
          json.gsub! "#{name}--", "ruby-"
          json.gsub!(/-HEAD-[a-f0-9]+/, "-dev")
          json.gsub!(".sequoia.", ".ventura.")
          json.gsub!(".arm64_sequoia.", ".arm64_sonoma.")
          json.gsub!(".bottle.", variant_tag)
          json.gsub! ERB::Util.url_encode(name), "ruby"
          hash = JSON.parse(json)
          bottle_name = name.gsub(/^rv-/, "")
          if variants.any?
            # Keep variants apart from the default build when `rv-upload` merges JSON files,
            # and publish them as their own GitHub Packages image.
            bottle_name = bottle_name.sub(/\Aruby/, "ruby-#{variants.join("-")}")
            hash = hash.transform_keys { |key| "#{key}-#{variants.join("-")}" }
          end
          hash[hash.keys.first]["formula"]["name"] = bottle_name
          hash[hash.keys.first]["formula"]["pkg_version"] = Date.today.to_s.tr("-", "")
          hash[hash.keys.first]["formula"]["pkg_version"] << "-" << commit if commit
          File.write j, JSON.generate(hash)
        end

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
