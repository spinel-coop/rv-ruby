require File.expand_path("../Abstract/rv-portable-formula", __dir__)

class RvPortableLibffi < RvPortableFormula
  desc "Portable Foreign Function Interface library"
  homepage "https://sourceware.org/libffi/"
  url "https://github.com/libffi/libffi/releases/download/v3.8.3/libffi-3.8.3.tar.gz"
  sha256 "ec4eced49619165c5a18a66b00a0a501250e74eb1b0e7b6547c8beabf95a98e2"
  license "MIT"

  livecheck do
    formula "libffi"
  end

  bottle do
    root_url "https://ghcr.io/v2/spinel-coop/rv-ruby"
    rebuild 2
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "f5864be0f2ccdf09292c3bbd74c8b6b1cfc0e38f0ff99f9411723126de84afc8"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "d49f59360fe1f5121d1c9ae4c8bd7100a14413f6197293b8e0e70473f3c65743"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "6d08893f2ae417e67f335c0545262323f2be49a1c84ac75662b33cc151c64283"
  end

  def install
    system "./configure", *portable_configure_args,
                          *std_configure_args,
                          "--enable-static",
                          "--disable-shared",
                          "--disable-docs"
    system "make", "install"
  end

  test do
    (testpath/"closure.c").write <<~EOS
      #include <stdio.h>
      #include <ffi.h>
      /* Acts like puts with the file given at time of enclosure. */
      void puts_binding(ffi_cif *cif, void *ret, void** args, void *stream)
      {
        *(unsigned int *)ret = fputs(*(char **)args[0], (FILE *)stream);
      }
      int main()
      {
        ffi_cif cif;
        ffi_type *args[1];
        ffi_closure *closure;
        int (*bound_puts)(char *);
        int rc;
        /* Allocate closure and bound_puts */
        closure = ffi_closure_alloc(sizeof(ffi_closure), &bound_puts);
        if (closure)
          {
            /* Initialize the argument info vectors */
            args[0] = &ffi_type_pointer;
            /* Initialize the cif */
            if (ffi_prep_cif(&cif, FFI_DEFAULT_ABI, 1,
                             &ffi_type_uint, args) == FFI_OK)
              {
                /* Initialize the closure, setting stream to stdout */
                if (ffi_prep_closure_loc(closure, &cif, puts_binding,
                                         stdout, bound_puts) == FFI_OK)
                  {
                    rc = bound_puts("Hello World!");
                    /* rc now holds the result of the call to fputs */
                  }
              }
          }
        /* Deallocate both closure, and bound_puts */
        ffi_closure_free(closure);
        return 0;
      }
    EOS

    flags = ["-L#{lib}", "-lffi", "-I#{include}"]
    system ENV.cc, "-o", "closure", "closure.c", *(flags + ENV.cflags.to_s.split)
    system "./closure"
  end
end
