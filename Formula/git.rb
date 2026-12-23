# typed: strict
# frozen_string_literal: true

# Self-contained Git for Intel macOS, derived from homebrew-core's git formula.
#
# homebrew-core no longer has Intel macOS bottles, so installing or upgrading
# its git compiles git, pcre2 and gettext locally. This formula installs the
# same files, but links static pcre2 and libintl built from resources, so the
# bottle built by .github/workflows/intel-bottle.yml has no Homebrew runtime
# dependency.
class Git < Formula
  desc "Distributed revision control system (self-contained build)"
  homepage "https://git-scm.com"
  url "https://mirrors.edge.kernel.org/pub/software/scm/git/git-2.98.0.tar.xz"
  sha256 "e47d8a27b093a7f1c3bb7dd0b11af9a9f187b14b62349033f45e7e3c7ad15725"
  license all_of: [
    "GPL-2.0-only",
    "GPL-2.0-or-later",  # imap-send.c; trace.c; ...
    "LGPL-2.1-or-later", # xdiff/
    "BSD-3-Clause",      # xdiff/xhistogram.c; reftable/
    "MIT",               # khash.h; sha1dc/
  ]

  livecheck do
    url "https://mirrors.edge.kernel.org/pub/software/scm/git/"
    regex(/href=.*?git[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://github.com/kitdine/homebrew-tap/releases/download/git-2.98.0"
    sha256 sequoia: "5134d90660962be558d215652e7834c3c3fb667209fa4e2733942c6c8d5df478"
  end

  depends_on :macos

  uses_from_macos "curl"
  uses_from_macos "expat"

  resource "Authen::SASL" do
    url "https://cpan.metacpan.org/authors/id/E/EH/EHUELS/Authen-SASL-2.2000.tar.gz"
    sha256 "8cdf5a7f185448b614471675dae5b26f8c6e330b62264c3ff5d91172d6889b99"
  end

  resource "html" do
    url "https://mirrors.edge.kernel.org/pub/software/scm/git/git-htmldocs-2.98.0.tar.xz"
    sha256 "4e60669613ddf2a06ffb68f8ea2d7010b2292133c07f25aece3552f13d365ab9"

    livecheck do
      formula :parent
    end
  end

  resource "man" do
    url "https://mirrors.edge.kernel.org/pub/software/scm/git/git-manpages-2.98.0.tar.xz"
    sha256 "36be2202577841bf61fbf5c7fe52bc82e9ad0656df4d01633353396c0df2b39d"

    livecheck do
      formula :parent
    end
  end

  resource "Net::SMTP::SSL" do
    url "https://cpan.metacpan.org/authors/id/R/RJ/RJBS/Net-SMTP-SSL-1.04.tar.gz"
    sha256 "7b29c45add19d3d5084b751f7ba89a8e40479a446ce21cfd9cc741e558332a00"
  end

  # Linked statically; used only at build time.
  resource "pcre2" do
    url "https://github.com/PCRE2Project/pcre2/releases/download/pcre2-10.50/pcre2-10.50.tar.bz2"
    sha256 "7fab184d17d8f24f52deb4eb3782af7484541913cbc75295c5d292b1cf9e1a1d"
  end

  # Provides static libintl, and msgfmt for building the translations.
  resource "gettext" do
    url "https://ftpmirror.gnu.org/gettext/gettext-1.0.tar.gz"
    mirror "https://ftp.gnu.org/gnu/gettext/gettext-1.0.tar.gz"
    sha256 "85d99b79c981a404874c02e0342176cf75c7698e2b51fe41031cf6526d974f1a"
  end

  def install
    odie "html resource needs to be updated" if build.stable? && version != resource("html").version
    odie "man resource needs to be updated" if build.stable? && version != resource("man").version

    static = buildpath/"static-deps"
    resource("pcre2").stage do
      system "./configure", "--prefix=#{static}", "--disable-shared", "--enable-static", "--enable-jit"
      system "make"
      system "make", "install"
    end
    resource("gettext").stage do
      # Same Clang and iconv workarounds as homebrew-core's gettext formula.
      cflags = "#{ENV.cflags} -Wno-incompatible-function-pointer-types"
      # Skip gettext's `spit` tool: it is not needed here, and an installed json-c breaks its build.
      inreplace "gettext-tools/configure", "-ljson-c", "-ljson-c-disabled"
      system "./configure", "--prefix=#{static}", "--disable-shared", "--enable-static",
             "--with-included-gettext", "--with-included-glib", "--with-included-libcroco",
             "--with-included-libunistring", "--disable-java", "--disable-csharp", "--without-emacs",
             "--without-git", "--without-cvs", "--without-xz",
             "am_cv_func_iconv_works=yes", "CFLAGS=#{cflags}"
      system "make"
      ENV.deparallelize { system "make", "install" }
    end
    ENV.prepend_path "PATH", static/"bin"

    # If these things are installed, tell Git build system not to use them
    ENV["NO_HOMEBREW"] = "1"
    ENV["NO_FINK"] = "1"
    ENV["NO_DARWIN_PORTS"] = "1"
    ENV["PYTHON_PATH"] = "/usr/bin/python3"
    ENV["PERL_PATH"] = "/usr/bin/perl"
    ENV["USE_LIBPCRE2"] = "1"
    ENV["INSTALL_SYMLINKS"] = "1"
    ENV["LIBPCREDIR"] = static
    ENV["V"] = "1" # build verbosely

    perl_version = Utils.safe_popen_read("/usr/bin/perl", "--version")[/v(\d+\.\d+)(?:\.\d+)?/, 1]

    ENV["PERLLIB_EXTRA"] = %w[
      /Library/Developer/CommandLineTools
      /Applications/Xcode.app/Contents/Developer
    ].map { |p| "#{p}/Library/Perl/#{perl_version}/darwin-thread-multi-2level" }.join(":")

    # Static libintl needs CoreFoundation on macOS.
    cflags = "#{ENV.cflags} -I#{static}/include"
    ldflags = "#{ENV.ldflags} -L#{static}/lib -framework CoreFoundation"

    # The git-gui and gitk tools are installed by a separate formula (git-gui)
    # to avoid a dependency on tcl-tk and to avoid using the broken system
    # tcl-tk (see https://github.com/Homebrew/homebrew-core/issues/36390)
    # This is done by setting the NO_TCLTK make variable.
    args = %W[
      prefix=#{prefix}
      sysconfdir=#{etc}
      CC=#{ENV.cc}
      CFLAGS=#{cflags}
      LDFLAGS=#{ldflags}
      NO_TCLTK=1
      NO_RUST=1
      NO_OPENSSL=1
      APPLE_COMMON_CRYPTO=1
    ]

    # Make sure `git` looks in `opt_prefix` instead of the Cellar.
    # Otherwise, Cellar references propagate to generated plists from `git maintenance`.
    inreplace "Makefile", /(-DFALLBACK_RUNTIME_PREFIX=")[^"]+/, "\\1#{opt_prefix}"

    system "make", "install", *args

    git_core = libexec/"git-core"
    rm git_core/"git-svn"

    # Install the macOS keychain credential helper
    cd "contrib/credential/osxkeychain" do
      system "make", *args
      git_core.install "git-credential-osxkeychain"
      system "make", "clean"
    end

    # Generate diff-highlight perl script executable
    cd "contrib/diff-highlight" do
      system "make"
    end

    # Install the netrc credential helper
    cd "contrib/credential/netrc" do
      system "make", "test"
      git_core.install "git-credential-netrc"
    end

    # Install git-subtree
    cd "contrib/subtree" do
      system "make", "CC=#{ENV.cc}",
                     "CFLAGS=#{cflags}",
                     "LDFLAGS=#{ldflags}"
      git_core.install "git-subtree"
    end

    # Install git-jump
    cd "contrib/git-jump" do
      git_core.install "git-jump"
    end

    # install the completion script first because it is inside "contrib"
    bash_completion.install "contrib/completion/git-completion.bash"
    bash_completion.install "contrib/completion/git-prompt.sh"
    zsh_completion.install "contrib/completion/git-completion.zsh" => "_git"
    cp "#{bash_completion}/git-completion.bash", zsh_completion
    cp "#{bash_completion}/git-prompt.sh", zsh_completion

    (share/"git-core").install "contrib"

    # We could build the manpages ourselves, but the build process depends
    # on many other packages, and is somewhat crazy, this way is easier.
    man.install resource("man")
    (share/"doc/git-doc").install resource("html")

    # Make html docs world-readable
    chmod 0644, Dir["#{share}/doc/git-doc/**/*.{html,txt}"]
    chmod 0755, Dir["#{share}/doc/git-doc/{RelNotes,howto,technical}"]

    # git-send-email needs Net::SMTP::SSL or Net::SMTP >= 2.34 and Authen::SASL
    resource("Net::SMTP::SSL").stage do
      (share/"perl5").install "lib/Net"
    end

    resource("Authen::SASL").stage do
      (share/"perl5").install "lib/Authen"
    end

    # This is only created when building against system Perl, but it isn't
    # purged by Homebrew's post-install cleaner because that doesn't check
    # "Library" directories. It is however pointless to keep around as it
    # only contains the perllocal.pod installation file.
    perl_dir = prefix/"Library/Perl"
    rm_r perl_dir if perl_dir.exist?

    # Set the macOS keychain credential helper by default
    # (as Apple's CLT's git also does this).
    (buildpath/"gitconfig").write <<~EOS
      [credential]
      \thelper = osxkeychain
    EOS
    etc.install "gitconfig"
  end

  def caveats
    <<~EOS
      The Tcl/Tk GUIs (e.g. gitk, git-gui) are now in the `git-gui` formula.
      Subversion interoperability (git-svn) is now in the `git-svn` formula.
    EOS
  end

  test do
    system bin/"git", "init"
    %w[haunted house].each { |f| touch testpath/f }
    system bin/"git", "add", "haunted", "house"
    system bin/"git", "config", "user.name", "'A U Thor'"
    system bin/"git", "config", "user.email", "author@example.com"
    system bin/"git", "commit", "-a", "-m", "Initial Commit"
    assert_equal "haunted\nhouse", shell_output("#{bin}/git ls-files").strip

    # Check that our `inreplace` for the `Makefile` does not break.
    # If this assertion fails, please fix the `inreplace` instead of removing this test.
    # The failure of this test means that `git` will generate broken launchctl plist files.
    refute_match HOMEBREW_CELLAR.to_s, shell_output("#{bin}/git --exec-path")

    # Everything homebrew-core's git ships must be here too.
    git_core = libexec/"git-core"
    %w[git-credential-osxkeychain git-credential-netrc git-jump git-subtree git-remote-https git-send-email].each do |cmd|
      assert_predicate git_core/cmd, :executable?, "missing #{cmd}"
    end
    assert_equal "osxkeychain", shell_output("#{bin}/git config --system credential.helper").strip

    # PCRE support and translations are compiled in.
    (testpath/"pcre.txt").write "spooky\n"
    system bin/"git", "add", "pcre.txt"
    assert_equal "pcre.txt:1:spooky\n", shell_output("#{bin}/git grep -nP '^sp(?=ooky)'")
    assert_path_exists share/"locale/de/LC_MESSAGES/git.mo"

    # git-send-email's Perl modules load.
    system "/usr/bin/perl", "-I#{share}/perl5", "-MNet::SMTP::SSL", "-MAuthen::SASL", "-e", "1"

    # No dynamic library outside the OS may be linked.
    [bin/"git", bin/"scalar", git_core/"git-remote-https", git_core/"git-credential-osxkeychain"].each do |file|
      linked = shell_output("otool -L #{file}").lines.drop(1).map { |l| l.strip.split.first }
      foreign = linked.reject { |p| p.start_with?("/usr/lib/", "/System/") }
      assert_empty foreign, "#{file} links non-system libraries: #{foreign.join(", ")}"
    end
  end
end
