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
    rebuild 1
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e3b0a197e66ad0875b3afa667f12e9552e7a6d4443e5372616ea149992627a1f"
    sha256 cellar: :any_skip_relocation, arm64_linux:   "5549daee2850f9cdae9b5ecd5d2913deb67bbb35cf8a3d5efe711e4cde1c0c12"
    sha256 cellar: :any_skip_relocation, x86_64_linux:  "f102d334847f06218d2b5397760d366f9398e13c73662a36f8ff230a140ec497"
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
