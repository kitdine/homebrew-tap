# typed: strict
# frozen_string_literal: true

# Self-contained Nmap for Intel macOS.
#
# homebrew-core's nmap depends on openssl@4, python@3.15, lua, libssh2, pcre2
# and liblinear, none of which has an Intel macOS bottle, so installing or
# upgrading it compiles that whole chain locally. This formula instead uses the
# libraries bundled in the Nmap tarball, links a static OpenSSL built from a
# resource, and runs ndiff with the system /usr/bin/python3. The bottle built
# by .github/workflows/intel-bottle.yml therefore has no Homebrew runtime
# dependency. It installs the same commands as homebrew-core: nmap, ncat,
# nping and ndiff.
class Nmap < Formula
  desc "Port scanning utility for large networks (self-contained build)"
  homepage "https://nmap.org/"
  url "https://nmap.org/dist/nmap-7.993.tar.bz2"
  sha256 "270e55f04915bfcecb5db8feb959d4c5ba86a48c094520a4f1c07571e1c79c59"
  license :cannot_represent

  livecheck do
    url "https://nmap.org/download"
    regex(/href=.*?nmap[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://github.com/kitdine/homebrew-tap/releases/download/nmap-7.993"
    sha256 sequoia: "65717b2223de83d01ee2486593735413b7a9d43b9c9dcf13b95b259e6468175a"
  end

  depends_on :macos

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "libpcap"
  uses_from_macos "python" # ndiff runs with /usr/bin/python3 (stdlib only)
  uses_from_macos "zlib"

  conflicts_with "cern-ndiff", "ndiff", because: "both install `ndiff` binaries"

  resource "openssl" do
    url "https://github.com/openssl/openssl/releases/download/openssl-3.5.10/openssl-3.5.10.tar.gz"
    sha256 "809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03"
  end

  def install
    # Fix to missing VERSION file: https://github.com/nmap/nmap/pull/3111
    mv "libpcap/VERSION.txt", "libpcap/VERSION" if File.exist?("libpcap/VERSION.txt")

    # Static OpenSSL, used only at build time; nothing of it is installed.
    openssl_prefix = buildpath/"openssl-static"
    resource("openssl").stage do
      system "perl", "./Configure", "darwin64-#{Hardware::CPU.arch}-cc",
             "no-shared", "no-tests", "no-module",
             "--prefix=#{openssl_prefix}",
             "--libdir=lib",
             "--openssldir=/private/etc/ssl"
      system "make"
      system "make", "install_sw"
    end

    ENV.deparallelize

    args = %W[
      --with-openssl=#{openssl_prefix}
      --with-libpcap=#{MacOS.sdk_path}/usr/
      --with-liblua=included
      --with-libpcre=included
      --with-libssh2=included
      --with-liblinear=included
      --without-nmap-update
      --disable-universal
      --without-zenmap
      --without-ndiff
    ]

    system "./configure", *args, *std_configure_args
    system "make" # separate steps required otherwise the build fails
    system "make", "install"
    bin.glob("uninstall_*").map(&:unlink) # Users should use brew uninstall.

    libexec.install "ndiff/ndiff.py"
    (bin/"ndiff").write <<~SH
      #!/bin/sh
      exec /usr/bin/python3 "#{opt_libexec}/ndiff.py" "$@"
    SH
  end

  test do
    %w[nmap ncat nping].each do |cmd|
      # ncat prints its version on stderr.
      assert_match version.to_s, shell_output("#{bin}/#{cmd} --version 2>&1")
    end

    # No dynamic library outside the OS may be linked.
    %w[nmap ncat nping].each do |cmd|
      linked = shell_output("otool -L #{bin}/#{cmd}").lines.drop(1).map { |l| l.strip.split.first }
      foreign = linked.reject { |p| p.start_with?("/usr/lib/", "/System/") }
      assert_empty foreign, "#{cmd} links non-system libraries: #{foreign.join(", ")}"
    end

    system bin/"nmap", "-p1", "-oX", "scan1.xml", "127.0.0.1"
    cp "scan1.xml", "scan2.xml"
    system bin/"ndiff", "scan1.xml", "scan2.xml"
  end
end
