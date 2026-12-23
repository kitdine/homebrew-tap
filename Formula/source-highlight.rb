# typed: strict
# frozen_string_literal: true

# Self-contained GNU Source-highlight for Intel macOS, derived from homebrew-core's
# source-highlight formula.
#
# homebrew-core no longer has Intel macOS bottles. This formula installs the same
# files, but links a static boost_regex built from a resource, so the bottle
# built by .github/workflows/intel-bottle.yml does not need boost at run time.
class SourceHighlight < Formula
  desc "Source-code syntax highlighter (self-contained build)"
  homepage "https://www.gnu.org/software/src-highlite/"
  url "https://ftpmirror.gnu.org/src-highlite/source-highlight-3.1.9.tar.gz"
  mirror "https://ftp.gnu.org/gnu/src-highlite/source-highlight-3.1.9.tar.gz"
  sha256 "3a7fd28378cb5416f8de2c9e77196ec915145d44e30ff4e0ee8beb3fe6211c91"
  license "GPL-3.0-or-later"
  revision 7

  livecheck do
    url :stable
    regex(/href=.*?source-highlight[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://github.com/kitdine/homebrew-tap/releases/download/source-highlight-3.1.9"
    sha256 sequoia: "a85a753f449042a1418efd9adb49c313f323ec7df26f84676c64184d6816b14c"
  end

  depends_on :macos

  # Linked statically; used only at build time.
  resource "boost" do
    url "https://github.com/boostorg/boost/releases/download/boost-1.92.0/boost-1.92.0-b2-nodocs.tar.xz"
    sha256 "ea7b982002cc9dfbe59b0b217b206f470dc75f3de0bb2973d844118934d82411"
  end

  # Fix -flat_namespace being used on Big Sur and later.
  patch do
    url "https://raw.githubusercontent.com/Homebrew/formula-patches/03cf8088210822aa2c1ab544ed58ea04c897d9c4/libtool/configure-big_sur.diff"
    sha256 "35acd6aebc19843f1a2b3a63e880baceb0f5278ab1ace661e57a502d9d78c93c"
  end

  def install
    static = buildpath/"static-deps"
    resource("boost").stage do
      system "./bootstrap.sh", "--prefix=#{static}", "--with-libraries=regex", "--without-icu"
      system "./b2", "headers"
      system "./b2", "-j#{ENV.make_jobs}", "--prefix=#{static}", "--layout=system",
             "link=static", "threading=multi", "--disable-icu",
             "cxxflags=-std=c++17 -fPIC", "install"
    end

    ENV.cxx11
    system "./configure", "--disable-dependency-tracking",
                          "--prefix=#{prefix}",
                          "--with-boost=#{static}"
    system "make", "install"

    bash_completion.install "completion/source-highlight"
  end

  test do
    assert_match "GNU Source-highlight #{version}", shell_output("#{bin}/source-highlight -V")

    # Everything homebrew-core's source-highlight ships must be here too.
    %w[check-regexp cpp2html java2html source-highlight source-highlight-esc.sh
       source-highlight-settings src-hilite-lesspipe.sh].each do |cmd|
      assert_predicate bin/cmd, :executable?, "missing #{cmd}"
    end
    [lib/"libsource-highlight.a", lib/"libsource-highlight.dylib", include/"srchilite/sourcehighlight.h",
     man1/"source-highlight.1", bash_completion/"source-highlight"].each { |f| assert_path_exists f }

    # Language definitions are found from any working directory.
    (testpath/"a.c").write "int a;\n"
    cd "/" do
      assert_match(%r{<font[^>]*>int</font>}, shell_output("#{bin}/source-highlight -s c -f html -i #{testpath}/a.c"))
      assert_match "\e[", shell_output("#{bin}/source-highlight -s c -f esc -i #{testpath}/a.c")
    end

    # Only its own library and system libraries may be linked.
    [bin/"source-highlight", lib/"libsource-highlight.dylib"].each do |file|
      linked = shell_output("otool -L #{file}").lines.drop(1).map { |l| l.strip.split.first }
      foreign = linked.reject { |p| p.start_with?("/usr/lib/", "/System/") || p.include?("/source-highlight/") }
      assert_empty foreign, "#{file} links non-system libraries: #{foreign.join(", ")}"
    end
  end
end
