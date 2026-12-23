# typed: strict
# frozen_string_literal: true

# Self-contained GnuPG for Intel macOS, derived from homebrew-core's gnupg and
# pinentry formulae.
#
# homebrew-core no longer has Intel macOS bottles, so upgrading its gnupg compiles
# it and its library dependencies locally. This formula installs the same files,
# plus pinentry, but links every library statically from resources, so the bottle
# built by .github/workflows/intel-bottle.yml has no Homebrew runtime dependency.
# When a resource gets a security fix, bump it here and rebuild the bottle.
class Gnupg < Formula
  desc "GNU Privacy Guard (OpenPGP), self-contained build with pinentry"
  homepage "https://gnupg.org/"
  url "https://gnupg.org/ftp/gcrypt/gnupg/gnupg-2.5.25.tar.bz2"
  sha256 "cb92f9dd4815d2206682a0eb93e9dec884cf9bcead374ae6a7ca91df9f250091"
  license "GPL-3.0-or-later"

  livecheck do
    url :homepage
    regex(/The current version of GnuPG is v?(\d+(?:\.\d+)+)\. /i)
  end

  bottle do
    root_url "https://github.com/kitdine/homebrew-tap/releases/download/gnupg-2.5.25"
    sha256 sequoia: "894273f7c0cf6acf6828d3886d7a84aa31589c012fb28f099101e63ef0d79ef0"
  end

  depends_on "pkgconf" => :build
  depends_on :macos

  uses_from_macos "bzip2"
  uses_from_macos "openldap"
  uses_from_macos "sqlite"

  conflicts_with "pinentry", because: "this formula ships its own pinentry"

  # All resources except pinentry are linked statically and used only at build time.
  resource "gettext" do
    url "https://ftpmirror.gnu.org/gettext/gettext-1.0.tar.gz"
    mirror "https://ftp.gnu.org/gnu/gettext/gettext-1.0.tar.gz"
    sha256 "85d99b79c981a404874c02e0342176cf75c7698e2b51fe41031cf6526d974f1a"
  end

  resource "gmp" do
    url "https://ftpmirror.gnu.org/gmp/gmp-6.3.0.tar.xz"
    mirror "https://ftp.gnu.org/gnu/gmp/gmp-6.3.0.tar.xz"
    sha256 "a3c2b80201b89e68616f4ad30bc66aee4927c3ce50e33929ca819d5c43538898"
  end

  resource "gnutls" do
    url "https://www.gnupg.org/ftp/gcrypt/gnutls/v3.8/gnutls-3.8.14.tar.xz"
    sha256 "7e2d258071f5db9620aa7ff34259331d004f7beafa3eb18560cfaf60acfbf02a"
  end

  resource "libassuan" do
    url "https://gnupg.org/ftp/gcrypt/libassuan/libassuan-3.0.2.tar.bz2"
    sha256 "d2931cdad266e633510f9970e1a2f346055e351bb19f9b78912475b8074c36f6"
  end

  resource "libgcrypt" do
    url "https://gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-1.12.5.tar.bz2"
    sha256 "e44f3071bd66b6b06b7982af42bef28001984f7ea240f9fa74b575202686cbdd"
  end

  resource "libgpg-error" do
    url "https://gnupg.org/ftp/gcrypt/libgpg-error/libgpg-error-1.62.tar.bz2"
    sha256 "d83366a8b18ed79fcd8225bf5711bf7091edde40728b6a490b8ad0a7c012efd7"
  end

  resource "libidn2" do
    url "https://ftpmirror.gnu.org/libidn/libidn2-2.3.8.tar.gz"
    mirror "https://ftp.gnu.org/gnu/libidn/libidn2-2.3.8.tar.gz"
    sha256 "f557911bf6171621e1f72ff35f5b1825bb35b52ed45325dcdee931e5d3c0787a"
  end

  resource "libksba" do
    url "https://gnupg.org/ftp/gcrypt/libksba/libksba-1.9.2.tar.bz2"
    sha256 "c7e7cf0fa8c556bcd80758bf2dc842bc023fd07461ea684789029db4252c1122"
  end

  resource "libtasn1" do
    url "https://ftpmirror.gnu.org/libtasn1/libtasn1-4.21.0.tar.gz"
    mirror "https://ftp.gnu.org/gnu/libtasn1/libtasn1-4.21.0.tar.gz"
    sha256 "1d8a444a223cc5464240777346e125de51d8e6abf0b8bac742ac84609167dc87"
  end

  resource "libunistring" do
    url "https://ftpmirror.gnu.org/libunistring/libunistring-1.5.tar.gz"
    mirror "https://ftp.gnu.org/gnu/libunistring/libunistring-1.5.tar.gz"
    sha256 "5b0ecd46cbf225375f20ab4056197e66a7ac590e2684c069af407ae3383c9d81"
  end

  resource "libusb" do
    url "https://github.com/libusb/libusb/releases/download/v1.0.30/libusb-1.0.30.tar.bz2"
    sha256 "fea36f34f9156400209595e300840767ab1a385ede1dc7ee893015aea9c6dbaf"
  end

  resource "nettle" do
    url "https://ftpmirror.gnu.org/nettle/nettle-4.0.tar.gz"
    mirror "https://ftp.gnu.org/gnu/nettle/nettle-4.0.tar.gz"
    sha256 "3addbc00da01846b232fb3bc453538ea5468da43033f21bb345cb1e9073f5094"
  end

  resource "npth" do
    url "https://gnupg.org/ftp/gcrypt/npth/npth-1.8.tar.bz2"
    sha256 "8bd24b4f23a3065d6e5b26e98aba9ce783ea4fd781069c1b35d149694e90ca3e"
  end

  resource "pinentry" do
    url "https://www.gnupg.org/ftp/gcrypt/pinentry/pinentry-1.3.3.tar.bz2"
    sha256 "c2970f16d6afb66ecddfca767d743936c86239bff936eed7fd7597a678414b63"
  end

  resource "readline" do
    url "https://ftpmirror.gnu.org/readline/readline-8.3.tar.gz"
    mirror "https://ftp.gnu.org/gnu/readline/readline-8.3.tar.gz"
    sha256 "fe5383204467828cd495ee8d1d3c037a7eba1389c22bc6a041f627976f9061cc"

    patch :p0 do
      url "https://ftpmirror.gnu.org/readline/readline-8.3-patches/readline83-001"
      mirror "https://ftp.gnu.org/gnu/readline/readline-8.3-patches/readline83-001"
      sha256 "21f0a03106dbe697337cd25c70eb0edbaa2bdb6d595b45f83285cdd35bac84de"
    end

    patch :p0 do
      url "https://ftpmirror.gnu.org/readline/readline-8.3-patches/readline83-002"
      mirror "https://ftp.gnu.org/gnu/readline/readline-8.3-patches/readline83-002"
      sha256 "e27364396ba9f6debf7cbaaf1a669e2b2854241ae07f7eca74ca8a8ba0c97472"
    end

    patch :p0 do
      url "https://ftpmirror.gnu.org/readline/readline-8.3-patches/readline83-003"
      mirror "https://ftp.gnu.org/gnu/readline/readline-8.3-patches/readline83-003"
      sha256 "72dee13601ce38f6746eb15239999a7c56f8e1ff5eb1ec8153a1f213e4acdb29"
    end

    patch :p0 do
      url "https://ftpmirror.gnu.org/readline/readline-8.3-patches/readline83-004"
      mirror "https://ftp.gnu.org/gnu/readline/readline-8.3-patches/readline83-004"
      sha256 "1f189c4566aa35950964647b9ec3be1a821e42b86048129c63eb7f9d4d2f5a74"
    end

    patch :p0 do
      url "https://ftpmirror.gnu.org/readline/readline-8.3-patches/readline83-005"
      mirror "https://ftp.gnu.org/gnu/readline/readline-8.3-patches/readline83-005"
      sha256 "5481adbe161c9f6ba972c74db9e18c7aa351d3df3035cc4a673a1aa06247d1c6"
    end

    patch :p0 do
      url "https://ftpmirror.gnu.org/readline/readline-8.3-patches/readline83-006"
      mirror "https://ftp.gnu.org/gnu/readline/readline-8.3-patches/readline83-006"
      sha256 "4ebd261a608287796e171af0ea9af5a1e3122e46672accda2484b6698c47c1a4"
    end
  end

  def install
    static = buildpath/"static-deps"
    static_args = ["--prefix=#{static}", "--disable-shared", "--enable-static"]

    resource("gettext").stage do
      # Same Clang and iconv workarounds as homebrew-core's gettext formula.
      cflags = "#{ENV.cflags} -Wno-incompatible-function-pointer-types"
      # Skip gettext's `spit` tool: it is not needed here, and an installed json-c breaks its build.
      inreplace "gettext-tools/configure", "-ljson-c", "-ljson-c-disabled"
      system "./configure", *static_args,
             "--with-included-gettext", "--with-included-glib", "--with-included-libcroco",
             "--with-included-libunistring", "--disable-java", "--disable-csharp", "--without-emacs",
             "--without-git", "--without-cvs", "--without-xz",
             "am_cv_func_iconv_works=yes", "CFLAGS=#{cflags}"
      system "make"
      ENV.deparallelize { system "make", "install" }
    end

    ENV.prepend_path "PATH", static/"bin"
    ENV.prepend_path "PKG_CONFIG_PATH", static/"lib/pkgconfig"
    ENV.append "CPPFLAGS", "-I#{static}/include"
    ENV.append "LDFLAGS", "-L#{static}/lib"
    # Static libintl needs iconv and CoreFoundation on macOS.
    ENV.append "LIBS", "-lintl -liconv -framework CoreFoundation"

    resource("gmp").stage do
      system "./configure", *static_args, "--with-pic",
             "--build=#{Hardware.oldest_cpu}-apple-darwin#{OS.kernel_version.major}"
      system "make"
      system "make", "check"
      system "make", "install"
    end
    %w[libunistring libidn2 libtasn1].each do |name|
      resource(name).stage do
        system "./configure", *static_args, "--disable-doc"
        system "make", "install"
      end
    end
    resource("nettle").stage do
      system "./configure", *static_args, "--disable-openssl", "--disable-documentation", "--libdir=#{static}/lib"
      system "make"
      system "make", "check"
      system "make", "install"
    end
    resource("gnutls").stage do
      system "./configure", *static_args,
             "--disable-doc", "--disable-tests", "--disable-tools", "--disable-cxx", "--disable-libdane",
             "--disable-heartbeat-support", "--without-p11-kit", "--without-brotli", "--without-zstd",
             "--without-tpm", "--without-tpm2",
             "--with-default-trust-store-file=/etc/ssl/cert.pem"
      system "make", "install"
    end
    resource("libusb").stage do
      system "./configure", *static_args
      system "make", "install"
    end
    resource("readline").stage do
      system "./configure", *static_args, "--with-curses"
      system "make", "install"
    end

    resource("libgpg-error").stage do
      # The library looks up its message catalogs at run time, so ship them with this formula.
      # Its doc directory has to be built: it holds yat2m, which generates the gnupg man pages.
      system "./configure", *static_args, "--disable-tests",
             "--localedir=#{opt_share}/locale"
      system "make", "install", "localedir=#{share}/locale"
    end
    resource("libgcrypt").stage do
      system "./configure", *static_args, "--disable-asm", "--disable-doc",
             "--with-libgpg-error-prefix=#{static}"
      # The jitter entropy collector must be built without optimisations
      ENV.O0 { system "make", "-C", "random", "rndjent.o", "rndjent.lo" }
      system "make"
      system "make", "check"
      system "make", "install"
    end
    resource("libassuan").stage do
      # Fixes duplicate symbols errors - https://lists.gnupg.org/pipermail/gnupg-devel/2024-July/035614.html
      system "./configure", *static_args, "--with-libgpg-error-prefix=#{static}",
             "CFLAGS=#{ENV.cflags} -std=gnu89"
      system "make", "install"
    end
    resource("libksba").stage do
      system "./configure", *static_args, "--with-libgpg-error-prefix=#{static}"
      system "make"
      system "make", "check"
      system "make", "install"
    end
    resource("npth").stage do
      system "./configure", *static_args
      system "make", "install"
    end

    resource("pinentry").stage do
      system "./configure", "--disable-silent-rules",
             "--disable-pinentry-fltk", "--disable-pinentry-gnome3", "--disable-pinentry-gtk2",
             "--disable-pinentry-qt", "--disable-pinentry-qt5", "--disable-pinentry-tqt",
             "--enable-pinentry-tty",
             "--with-libgpg-error-prefix=#{static}", "--with-libassuan-prefix=#{static}",
             "CFLAGS=#{ENV.cflags} -Wno-implicit-function-declaration",
             *std_configure_args
      system "make", "install"
    end

    ENV.append "CPPFLAGS", "-I#{static}/include/libusb-1.0"
    ENV.append "LIBS", "-framework IOKit -framework Security -lobjc"
    # gnutls.pc lists its own dependencies as private, which static linking needs.
    ENV["LIBGNUTLS_CFLAGS"] = "-I#{static}/include"
    ENV["LIBGNUTLS_LIBS"] = "-L#{static}/lib -lgnutls -lhogweed -lnettle -lgmp -lidn2 -lunistring -ltasn1 -lz"

    # gpgscm otherwise hard-codes /tmp on Unix.
    inreplace "tests/gpgscm/tests.scm", "(get-temp-path)", '(getenv "TMPDIR")'

    odie "yat2m is missing, so the man pages cannot be built" unless (static/"bin/yat2m").executable?
    mkdir "build" do
      system "../configure", "--disable-silent-rules",
                             "--enable-all-tests",
                             "--sysconfdir=#{etc}",
                             "--with-pinentry-pgm=#{opt_bin}/pinentry",
                             "--with-readline=#{static}",
                             "--with-libgpg-error-prefix=#{static}",
                             "--with-libgcrypt-prefix=#{static}",
                             "--with-libassuan-prefix=#{static}",
                             "--with-libksba-prefix=#{static}",
                             "--with-npth-prefix=#{static}",
                             *std_configure_args
      system "make"
      system "make", "check"
      system "make", "install"
    end

    # Configure scdaemon as recommended by upstream developers
    # https://dev.gnupg.org/T5415#145864
    # write to buildpath then install to ensure existing files are not clobbered
    (buildpath/"scdaemon.conf").write <<~CONF
      disable-ccid
    CONF
    pkgetc.install "scdaemon.conf"
  end

  post_install_steps do
    mkdir_p "run", base: :var
    terminate_process "gpg-agent", must_succeed: false
  end

  test do
    # Everything homebrew-core's gnupg and pinentry ship must be here too.
    %w[dirmngr dirmngr-client gpg gpg-agent gpg-authcode-sign.sh gpg-card gpg-connect-agent
       gpg-mail-tube gpg-wks-client gpg-wks-server gpgconf gpgparsemail gpgscm gpgsm gpgsplit
       gpgtar gpgv kbxutil watchgnupg pinentry pinentry-curses pinentry-tty].each do |cmd|
      assert_predicate bin/cmd, :executable?, "missing #{cmd}"
    end
    %w[dirmngr_ldap gpg-auth gpg-check-pattern gpg-pair-tool gpg-preset-passphrase gpg-protect-tool
       gpg-wks-client keyboxd scdaemon].each do |cmd|
      assert_predicate libexec/cmd, :executable?, "missing #{cmd}"
    end
    %w[addgnupghome applygnupgdefaults].each { |cmd| assert_predicate sbin/cmd, :executable?, "missing #{cmd}" }
    assert_path_exists share/"locale/de/LC_MESSAGES/gnupg2.mo"
    assert_path_exists share/"locale/de/LC_MESSAGES/libgpg-error.mo"
    assert_match "disable-ccid", (etc/"gnupg/scdaemon.conf").read

    # Generate a key, sign, verify, encrypt and decrypt.
    gpg = [bin/"gpg", "--batch", "--passphrase", "", "--pinentry-mode", "loopback"]
    system(*gpg, "--quick-gen-key", "Testing <testing@example.invalid>", "default", "default", "1d")
    (testpath/"test.txt").write "Hello World!"
    begin
      system(*gpg, "--detach-sign", "test.txt")
      system bin/"gpg", "--verify", "test.txt.sig", "test.txt"
      system(*gpg, "--trust-model", "always", "-r", "testing@example.invalid", "-o", "test.gpg", "-e", "test.txt")
      assert_equal "Hello World!", Utils.safe_popen_read(*gpg, "-d", "test.gpg")
      assert_match version.to_s, shell_output("#{bin}/gpg-connect-agent --dirmngr 'getinfo version' /bye")
      assert_match "pinentry", shell_output("#{bin}/gpgconf --list-components")
      assert_match "OK", pipe_output("#{bin}/pinentry-tty", "BYE\n")
    ensure
      system bin/"gpgconf", "--kill", "all"
    end

    # No dynamic library outside the OS may be linked.
    [*bin.children, *libexec.children].each do |file|
      next if file.binread(4) != "\xCF\xFA\xED\xFE".b

      linked = shell_output("otool -L #{file}").lines.drop(1).map { |l| l.strip.split.first }
      foreign = linked.reject { |p| p.start_with?("/usr/lib/", "/System/") }
      assert_empty foreign, "#{file} links non-system libraries: #{foreign.join(", ")}"
    end
  end
end
