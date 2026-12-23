# typed: strict
# frozen_string_literal: true

# GNU tar for Intel macOS, derived from homebrew-core's gnu-tar formula.
#
# homebrew-core no longer has Intel macOS bottles. This formula installs the same
# files; its bottle is built by .github/workflows/intel-bottle.yml and links only
# to system libraries.
class GnuTar < Formula
  desc "GNU version of the tar archiving utility"
  homepage "https://www.gnu.org/software/tar/"
  url "https://ftpmirror.gnu.org/gnu/tar/tar-1.35.tar.gz"
  mirror "https://ftp.gnu.org/gnu/tar/tar-1.35.tar.gz"
  sha256 "14d55e32063ea9526e057fbf35fcabd53378e769787eff7919c3755b02d2b57e"
  license "GPL-3.0-or-later"
  revision 1

  bottle do
    root_url "https://github.com/kitdine/homebrew-tap/releases/download/gnu-tar-1.35"
    sha256 cellar: :any_skip_relocation, sequoia: "ebf2fc628bfbe2ed598bb90df398bf85210cb0191b31254b02c4a09c83ee7034"
  end

  depends_on :macos

  def install
    # iconv is detected during configure process but -liconv is missing
    # from LDFLAGS as of gnu-tar 1.35. Remove in the next release.
    # See https://savannah.gnu.org/bugs/?64441.
    ENV.append "LDFLAGS", "-liconv"

    system "./configure", "--prefix=#{prefix}", "--mandir=#{man}", "--disable-nls", "--program-prefix=g"
    system "make", "install"

    # Symlink the executable into libexec/gnubin as "tar"
    (libexec/"gnubin").install_symlink bin/"gtar" => "tar"
    (libexec/"gnuman/man1").install_symlink man1/"gtar.1" => "tar.1"
    (libexec/"gnubin").install_symlink "../gnuman" => "man"
  end

  def caveats
    <<~EOS
      GNU "tar" has been installed as "gtar".
      If you need to use it as "tar", you can add a "gnubin" directory
      to your PATH from your bashrc like:

          PATH="#{opt_libexec}/gnubin:$PATH"
    EOS
  end

  test do
    assert_match "tar (GNU tar) #{version}", shell_output("#{bin}/gtar --version")
    (testpath/"test").write("test")
    system bin/"gtar", "-czvf", "test.tar.gz", "test"
    assert_match "test", shell_output("#{bin}/gtar -xOzf test.tar.gz")
    assert_match "test", shell_output("#{opt_libexec}/gnubin/tar -xOzf test.tar.gz")
    assert_path_exists man1/"gtar.1"

    linked = shell_output("otool -L #{bin}/gtar").lines.drop(1).map { |l| l.strip.split.first }
    foreign = linked.reject { |p| p.start_with?("/usr/lib/", "/System/") }
    assert_empty foreign, "gtar links non-system libraries: #{foreign.join(", ")}"
  end
end
