# rv ruby binaries

Tools to build versions of Ruby that can be installed and run from anywhere on the filesystem.

## How do I use these rubies

First, [install `rv`](https://github.com/spinel-coop/rv), and then run `rv ruby install`.

## Local development

- Run `bin/setup` to tap your checkout of this repo as `spinel-coop/rv-ruby`.
- Run e.g. `bin/package 3.4.5` to build Ruby 3.4.5 locally with YJIT.
- Run e.g. `bin/package-alpine rv-ruby@3.4.5` to use Docker to build Ruby 3.4.5 on Alpine Linux with musl libc.

## Portable bottles

The libraries that Ruby needs to build, like `openssl`, `libyaml`, and others, are all built by Homebrew into bottles and uploaded to GHCR for later use during actual Ruby builds. The library formulas are updated automatically by the updater flow, and once new bottles have been built, new Rubies are built and published using those bottles.

## Sanitizer builds

Ruby 3.4 and later can also be built with AddressSanitizer and UndefinedBehaviorSanitizer, for finding memory errors in Ruby and in native extensions. These builds are much slower and are never installed by default.

- Run e.g. `bin/package 4.0.9 --with-sanitizers` to build one locally. It needs Homebrew's `llvm`, and produces `ruby-4.0.9.<platform>.asan_ubsan.tar.gz`.
- Dispatch the release workflow with `sanitizers` checked to publish them, for macOS and glibc Linux. They sit beside the regular build in the bucket and aren't listed in the index. ASan doesn't support musl, so there are no Alpine sanitizer builds.
- On macOS, the ASan runtime is shipped in `lib/` next to Ruby.
- Native gems are compiled with the sanitizer flags, which needs clang 18 or later. On Linux any `clang` on `PATH` works. On macOS it must be Homebrew's (`brew install llvm`), because Apple clang's ASan instrumentation is incompatible with the LLVM runtime.

## How are new Ruby versions added

Every day, the [bump workflow](https://github.com/spinel-coop/rv-ruby/actions/workflows/bump.yml) checks ruby-lang.org for new releases and opens a pull request with a formula for each one. The pull request merges on its own once the new Ruby builds on every platform. If a build fails, it stays open until someone fixes or closes it.

To write the formula yourself, run `bin/rv-bump write`. Run `test/rv-bump-test` after changing `bin/rv-bump`.

## How do I issue a new release

[The release workflow](https://github.com/spinel-coop/rv-ruby/actions/workflows/release.yml) runs whenever a formula or abstract changes on `main`.

The release workflow builds ruby versions when their formula changes, or when dependencies have changed. Builds are numbered by the date they were created, with multiple builds on the same day getting a number after the date. The workflow uploads each individual ruby as it is built, adds an entry to the `rv.dev` index, and uploads to the GitHub release used by older `rv`. Any failed builds fail the final job, so the run is red until the build that failed is fixed and released again.

The [daily workflow](https://github.com/spinel-coop/rv-ruby/actions/workflows/daily.yml) publishes `ruby-dev` from Ruby's master branch the same way. It also adds the tarballs to the `daily` release of [rv-ruby-dev](https://github.com/spinel-coop/rv-ruby-dev), which is where older versions of `rv` look for it.

The workflow reads the `RV_RUBY_ACCESS_KEY_ID`, `RV_RUBY_SECRET_ACCESS_KEY`, `FASTLY_API_TOKEN`, `RV_BOT_CLIENT_ID` and `RV_BOT_PRIVATE_KEY` secrets, and the `RV_RUBY_REGION` and `FASTLY_SERVICE_ID` variables.

You can also dispatch the workflow yourself. Set `formula` to build only the rubies whose name contains it.

<details>
<summary>Manual steps are documented below.</summary>

### Build

Run `bin/setup`, then `bin/package 3.4.5` to build a ruby locally (or `bin/package-alpine rv-ruby@3.4.5` for Alpine). The tarball ends up in `rubies/`.

### Release

Set the Fastly bucket credentials, Fastly service API token, authenticate to GitHub:

```sh
export AWS_ACCESS_KEY_ID=...
export AWS_SECRET_ACCESS_KEY=...
export AWS_REGION=...
export AWS_ENDPOINT_URL=https://$AWS_REGION.object.fastlystorage.app
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required AWS_RESPONSE_CHECKSUM_VALIDATION=when_required
export FASTLY_API_TOKEN=...
export FASTLY_SERVICE_ID=...
export GITHUB_TOKEN=... # or `gh auth login`
```

Then run:

```sh
tools/release rubies
```

That will upload the tarballs, update and purge the index, and add the tarballs and `SHA256SUMS` to the `rubies` release. Running it again is safe.
</details>

## Rubies from other projects

`rv` also installs [RubyInstaller2](https://github.com/oneclick/rubyinstaller2)'s builds on Windows, and [JRuby](https://github.com/jruby/jruby). Every hour, the [mirror workflow](https://github.com/spinel-coop/rv-ruby/actions/workflows/mirror.yml) copies any new release of either into the bucket with `tools/mirror`, exactly as upstream published it. RubyInstaller2's build of Ruby's master branch is mirrored as `dev`, each time it is replaced.

Run `tools/mirror --bucket=rv-ruby --dry-run` to see what it would copy.

## Old builds

Every build that was ever published stays in the bucket until `tools/gc` removes it. A build can go 90 days after a newer one replaced it, which leaves time to roll back to it. The [weekly workflow](https://github.com/spinel-coop/rv-ruby/actions/workflows/gc.yml) only lists those builds. To delete them, dispatch it with `delete` checked.

## Thanks

Thanks to the [Homebrew](https://brew.sh) team for the [portable-ruby](https://github.com/Homebrew/homebrew-portable-ruby) code we used as a starting point.

## License

Code is under the [BSD 2-Clause "Simplified" License](/LICENSE.txt).
