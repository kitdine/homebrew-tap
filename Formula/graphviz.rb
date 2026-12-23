# typed: strict
# frozen_string_literal: true

# Self-contained Graphviz for Intel macOS, derived from homebrew-core's graphviz
# formula.
#
# homebrew-core no longer has Intel macOS bottles, so upgrading its graphviz
# compiles Rust and LLVM locally. This formula builds the libraries Graphviz's
# plugins load (cairo, pango, librsvg, gd and so on) from resources into its own
# libexec, so the bottle built by .github/workflows/intel-bottle.yml has no
# Homebrew runtime dependency. The plugins share one copy of each library, which
# is why they are dynamic here and not static.
class Graphviz < Formula
  desc "Graph visualization software from AT&T and Bell Labs (self-contained build)"
  homepage "https://graphviz.org/"
  url "https://gitlab.com/api/v4/projects/4207231/packages/generic/graphviz-releases/16.1.3/graphviz-16.1.3.tar.xz"
  sha256 "aa41b9b8f670bc5e898b79ea450751c4f8a6c726c5e15b5a76b0e083e88fd823"
  license "EPL-1.0"
  version_scheme 1

  livecheck do
    url "https://graphviz.org/download/source/"
    regex(/href=.*?graphviz[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    root_url "https://github.com/kitdine/homebrew-tap/releases/download/graphviz-16.1.3"
    sha256 sequoia: "a24a95eb89ced2b1e13cd7dea8d21dad17dbe43039f602034f50cb1574a5026d"
  end

  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on :macos

  uses_from_macos "bzip2"
  uses_from_macos "expat"
  uses_from_macos "libffi"
  uses_from_macos "libxml2"

  # The *-binary resources, cargo-c, meson and packaging are build tools and are not installed.
  resource "cairo" do
    url "https://cairographics.org/releases/cairo-1.18.6.tar.xz"
    sha256 "1c767308174337a74694da0f3ec069c271452163a1ef4540964c50c301f157d4"
  end

  resource "cargo-c" do
    url "https://github.com/lu-zero/cargo-c/archive/refs/tags/v0.10.28.tar.gz"
    sha256 "1069764333ff3ef36b8822be6a058d5241b4d12884ac003e7d66695a8a1238e9"
  end

  resource "cargo-c-lock" do
    url "https://github.com/lu-zero/cargo-c/releases/download/v0.10.28/Cargo.lock"
    sha256 "7272f5fdbaa92f4e29750286b6c9f3fde299c306ab21734be879f3b82159c12e"
  end

  resource "cmake-binary" do
    url "https://github.com/Kitware/CMake/releases/download/v4.5.2/cmake-4.5.2-macos-universal.tar.gz"
    sha256 "55d0cc30ab949dfa074a84cce5b90b45554ed035e032cd6470bc8dae09e86778"
  end

  resource "fontconfig" do
    url "https://gitlab.freedesktop.org/fontconfig/fontconfig/-/archive/2.18.4/fontconfig-2.18.4.tar.gz"
    sha256 "cecf4125622ed674d5630b6deaeff43e3695afe197bdcc560363a1820d858112"
  end

  resource "freetype" do
    url "https://downloads.sourceforge.net/project/freetype/freetype2/2.15.0/freetype-2.15.0.tar.xz"
    sha256 "93cd47eb719c325107f2d3cf087d06299e944c3b48a40b55537302304dea1dd5"
  end

  resource "fribidi" do
    url "https://github.com/fribidi/fribidi/releases/download/v1.0.18/fribidi-1.0.18.tar.xz"
    sha256 "1de5e8073d035388b71d0b2d452b1da1f8caeea8a7702997b401fe1b6250727f"
  end

  resource "gd" do
    url "https://github.com/libgd/libgd/releases/download/gd-2.3.3/libgd-2.3.3.tar.xz"
    sha256 "3fe822ece20796060af63b7c60acb151e5844204d289da0ce08f8fdf131e5a61"

    # Same upstream fix as homebrew-core's gd formula.
    patch do
      url "https://github.com/libgd/libgd/commit/f4bc1f5c26925548662946ed7cfa473c190a104a.patch?full_index=1"
      sha256 "1015f6e125f139a1e922ac4bc2a18abbc498b0142193fa692846bf0f344a3691"
    end
  end

  resource "gettext" do
    url "https://ftpmirror.gnu.org/gettext/gettext-1.0.tar.gz"
    mirror "https://ftp.gnu.org/gnu/gettext/gettext-1.0.tar.gz"
    sha256 "85d99b79c981a404874c02e0342176cf75c7698e2b51fe41031cf6526d974f1a"
  end

  resource "glib" do
    url "https://download.gnome.org/sources/glib/2.90/glib-2.90.3.tar.xz"
    sha256 "03210c169b2e5f122fd7e12070c7423f4fbf9139cecdeb9c6a11ef4d46773574"
  end

  resource "graphite2" do
    url "https://github.com/silnrsi/graphite/releases/download/1.3.15/graphite2-1.3.15.tgz"
    sha256 "c6bc8b4252724665297f7cad0c55897285c673f9b8e6db3522ace833593fe0b1"
  end

  resource "gts" do
    url "https://downloads.sourceforge.net/project/gts/gts/0.7.6/gts-0.7.6.tar.gz"
    sha256 "059c3e13e3e3b796d775ec9f96abdce8f2b3b5144df8514eda0cc12e13e8b81e"
  end

  resource "harfbuzz" do
    url "https://github.com/harfbuzz/harfbuzz/releases/download/15.2.0/harfbuzz-15.2.0.tar.xz"
    sha256 "e2ec49090744383cdbe7df808c1cedaafba06a97be8dc4211fe546ba585f12cb"
  end

  resource "jpeg-turbo" do
    url "https://github.com/libjpeg-turbo/libjpeg-turbo/releases/download/3.2.2/libjpeg-turbo-3.2.2.tar.gz"
    sha256 "6d47c2b56790451c118a7a5d6a905c7a0f0ca51ba7adeaf5321f576d95ed385a"
  end

  resource "libpng" do
    url "https://downloads.sourceforge.net/project/libpng/libpng16/1.6.59/libpng-1.6.59.tar.xz"
    sha256 "d80dd2a38a37f803cb9b6ac7b14bd6e74ddc3b654780a8380bdf93523fdb4389"
  end

  resource "librsvg" do
    url "https://download.gnome.org/sources/librsvg/2.63/librsvg-2.63.5.tar.xz"
    sha256 "66c5f04477d5a7b12da2d14fc7d7f4773b43ad3db77746d97d5d4c53c9858b2d"
  end

  resource "libtool" do
    url "https://ftpmirror.gnu.org/libtool/libtool-2.6.2.tar.xz"
    mirror "https://ftp.gnu.org/gnu/libtool/libtool-2.6.2.tar.xz"
    sha256 "2ef1067c16c97db930fd740cc9bc3d3ba9a583804ae5ac42cc3e8719e49e191e"
  end

  resource "meson" do
    url "https://github.com/mesonbuild/meson/releases/download/1.13.1/meson-1.13.1.tar.gz"
    sha256 "5d9174368bcbd90902a8283311ac28f8d8a4aca7e0a01a8da4d547917add3cf2"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pango" do
    url "https://download.gnome.org/sources/pango/1.59/pango-1.59.0.tar.xz"
    sha256 "83e24a8cb7fa42c7a679789bd9793179c9f1777524f25e301b77efd7d1f2bbc0"
  end

  resource "pcre2" do
    url "https://github.com/PCRE2Project/pcre2/releases/download/pcre2-10.50/pcre2-10.50.tar.bz2"
    sha256 "7fab184d17d8f24f52deb4eb3782af7484541913cbc75295c5d292b1cf9e1a1d"
  end

  resource "pixman" do
    url "https://cairographics.org/releases/pixman-0.46.4.tar.gz"
    sha256 "d09c44ebc3bd5bee7021c79f922fe8fb2fb57f7320f55e97ff9914d2346a591c"
  end

  resource "rust-binary" do
    url "https://static.rust-lang.org/dist/rust-1.100.1-x86_64-apple-darwin.tar.xz"
    sha256 "fcc73fde72f0b89120cf4a163cd0632da8c1b244a962af74c37ae7c330180de4"
  end

  resource "webp" do
    url "https://storage.googleapis.com/downloads.webmproject.org/releases/webp/libwebp-1.6.0.tar.gz"
    sha256 "e4ab7009bf0629fd11982d4c2aa83964cf244cffba7347ecd39019a9e38c4564"
  end

  def install
    deps = libexec
    tools = buildpath/"build-tools"
    (tools/"bin").mkpath

    # Meson needs a newer Python than macOS has. It is only a build tool, so use any Homebrew one.
    python = Dir[HOMEBREW_PREFIX/"opt/python@3.*/bin/python3.*"].grep(/python3\.\d+$/)
                                                                .max_by { |f| f[/\d+$/].to_i }
    odie "Building needs a Homebrew python@3.x" if python.nil?
    (tools/"bin").install_symlink python => "python3"

    resource("meson").stage { (tools/"meson").install Dir["*"] }
    (tools/"bin/meson").write <<~SH
      #!/bin/sh
      exec "#{tools}/bin/python3" "#{tools}/meson/meson.py" "$@"
    SH
    chmod 0755, tools/"bin/meson"
    resource("packaging").stage { (tools/"python").install Dir["src/*"] }
    resource("cmake-binary").stage { (tools/"cmake").install Dir["CMake.app/Contents/*"] }
    resource("rust-binary").stage do
      system "./install.sh", "--prefix=#{tools}/rust", "--disable-ldconfig",
             "--components=rustc,cargo,rust-std-x86_64-apple-darwin"
    end

    ENV["PYTHONPATH"] = tools/"python"
    ENV["CARGO_HOME"] = buildpath/"cargo-home"
    ENV.prepend_path "PATH", tools/"cmake/bin"
    ENV.prepend_path "PATH", tools/"rust/bin"
    ENV.prepend_path "PATH", tools/"bin"
    ENV.prepend_path "PATH", deps/"bin"
    ENV.prepend_path "PKG_CONFIG_PATH", deps/"lib/pkgconfig"
    ENV.append "CPPFLAGS", "-I#{deps}/include"
    ENV.append "LDFLAGS", "-L#{deps}/lib"

    autotools = ["--prefix=#{deps}", "--disable-static", "--enable-shared", "--disable-silent-rules"]
    cmake = %W[
      -DCMAKE_BUILD_TYPE=Release
      -DCMAKE_INSTALL_PREFIX=#{deps}
      -DCMAKE_INSTALL_LIBDIR=lib
      -DCMAKE_INSTALL_NAME_DIR=#{deps}/lib
      -DCMAKE_PREFIX_PATH=#{deps}
      -DBUILD_SHARED_LIBS=ON
    ]

    # Only libintl is needed, not the gettext tools.
    resource("gettext").stage do
      cd "gettext-runtime" do
        system "./configure", *autotools, "--with-included-gettext", "--disable-java", "--disable-csharp"
        system "make", "install"
      end
    end
    resource("pcre2").stage do
      system "./configure", *autotools, "--enable-jit"
      system "make", "install"
    end
    resource("libpng").stage do
      system "./configure", *autotools
      system "make", "install"
    end
    resource("jpeg-turbo").stage do
      # nasm is not worth another build dependency.
      system "cmake", "-S", ".", "-B", "build", *cmake, "-DWITH_JPEG8=1", "-DWITH_SIMD=0", "-DENABLE_STATIC=0"
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"
    end
    resource("webp").stage do
      tool_names = %w[ANIM_UTILS CWEBP DWEBP GIF2WEBP IMG2WEBP VWEBP WEBPINFO WEBPMUX EXTRAS]
      system "cmake", "-S", ".", "-B", "build", *cmake, *tool_names.map { |t| "-DWEBP_BUILD_#{t}=OFF" }
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"
    end
    resource("graphite2").stage do
      system "cmake", "-S", ".", "-B", "build", *cmake
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"
    end
    resource("freetype").stage do
      system "./configure", *autotools, "--without-brotli", "--without-harfbuzz"
      system "make", "install"
    end
    resource("libtool").stage do
      cd "libltdl" do
        system "./configure", *autotools, "--enable-ltdl-install"
        system "make", "install"
      end
    end

    meson_install = lambda do |*args|
      system "meson", "setup", "build", "--prefix=#{deps}", "--libdir=lib", "--buildtype=release",
             "--wrap-mode=nofallback", "--default-library=shared", *args
      system "meson", "compile", "-C", "build", "--verbose"
      system "meson", "install", "-C", "build"
    end

    resource("glib").stage do
      meson_install.call("--localstatedir=#{var}", "-Dintrospection=disabled", "-Dnls=disabled",
                         "-Dtests=false", "-Ddtrace=disabled", "-Dsysprof=disabled",
                         "-Dman-pages=disabled", "-Dbsymbolic_functions=false")
    end
    resource("fribidi").stage do
      meson_install.call("-Ddocs=false", "-Dbin=false", "-Dtests=false")
    end
    resource("pixman").stage do
      meson_install.call("-Dtests=disabled", "-Ddemos=disabled", "-Dgtk=disabled")
    end
    resource("fontconfig").stage do
      font_dirs = %w[/System/Library/Fonts /Library/Fonts ~/Library/Fonts]
      font_dirs << Dir["/System/Library/Assets{,V2}/com_apple_MobileAsset_Font*"].max
      meson_install.call("--localstatedir=#{var}", "--sysconfdir=#{deps}/etc", "-Ddoc=disabled",
                         "-Dtests=disabled", "-Dnls=disabled", "-Dtools=disabled", "-Dcache-build=disabled",
                         "-Dadditional-fonts-dirs=no", "-Ddefault-fonts-dirs=#{font_dirs.compact}")
    end
    resource("harfbuzz").stage do
      meson_install.call("-Dcoretext=enabled", "-Dfreetype=enabled", "-Dglib=enabled", "-Dgraphite=enabled",
                         "-Dgobject=disabled", "-Dcairo=disabled", "-Dicu=disabled", "-Dintrospection=disabled",
                         "-Dtests=disabled", "-Ddocs=disabled", "-Dutilities=disabled", "-Dbenchmark=disabled")
    end
    resource("cairo").stage do
      meson_install.call("-Dfontconfig=enabled", "-Dfreetype=enabled", "-Dpng=enabled", "-Dglib=enabled",
                         "-Dquartz=enabled", "-Dzlib=enabled", "-Dxcb=disabled", "-Dxlib=disabled",
                         "-Dlzo=disabled", "-Dtests=disabled")
    end
    resource("pango").stage do
      meson_install.call("-Dfontconfig=enabled", "-Dcairo=enabled", "-Dfreetype=enabled", "-Dxft=disabled",
                         "-Dlibthai=disabled", "-Dintrospection=disabled", "-Dsysprof=disabled")
    end
    resource("cargo-c").stage do
      resource("cargo-c-lock").stage(Pathname.pwd)
      system "cargo", "install", "--locked", "--path", ".", "--root", tools/"cargo-c",
             "--features", "vendored-openssl"
    end
    ENV.prepend_path "PATH", tools/"cargo-c/bin"
    resource("librsvg").stage do
      # cargo-c installs to the wrong place without this; see homebrew-core's librsvg.
      with_env(DESTDIR: "/") do
        meson_install.call("-Dintrospection=disabled", "-Dpixbuf=disabled", "-Dpixbuf-loader=disabled",
                           "-Ddocs=disabled", "-Dvala=disabled", "-Dtests=false", "-Davif=disabled",
                           "-Drsvg-convert=disabled")
      end
    end
    resource("gd").stage do
      system "./configure", *autotools, "--with-fontconfig=#{deps}", "--with-freetype=#{deps}",
             "--with-jpeg=#{deps}", "--with-png=#{deps}", "--with-webp=#{deps}", "--without-x", "--without-xpm",
             "--without-tiff", "--without-avif", "--without-heif", "--without-raqm", "--without-liq"
      system "make", "install"
    end
    resource("gts").stage do
      # Static: its old libtool cannot make proper dynamic libraries for current macOS.
      system "./configure", "--prefix=#{deps}", "--disable-shared", "--enable-static",
             "CFLAGS=#{ENV.cflags} -Wno-implicit-function-declaration -Wno-implicit-int"
      system "make", "install"
    end

    system "./configure", "--disable-silent-rules", "--disable-php", "--disable-swig", "--disable-tcl",
           "--with-quartz", "--without-gdk", "--without-gdk-pixbuf", "--without-gtk", "--without-poppler",
           "--without-qt", "--without-x", "--with-freetype2", "--with-gts",
           "--with-ltdl-include=#{deps}/include", "--with-ltdl-lib=#{deps}/lib", *std_configure_args
    system "make"
    system "make", "install"

    # Keep only what is needed at run time.
    keep = [deps/"lib", deps/"etc", deps/"share"]
    rm_r deps.children - keep
    rm_r (deps/"share").children - [deps/"share/fontconfig"]
    rm_r (deps/"lib").children.reject { |f| f.basename.to_s.include?(".dylib") }
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dot -V 2>&1")

    # The commands homebrew-core's graphviz ships must be here too.
    %w[acyclic bcomps ccomps circo cluster dijkstra dot dot2gxl dot_builtins dot_sandbox edgepaint fdp gc
       gml2gv graphml2gv gv2gml gv2gxl gvcolor gvgen gvmap gvmap.sh gvpack gvpr gxl2dot gxl2gv mm2gv neato
       nop osage patchwork prune sccmap sfdp tred twopi unflatten].each do |cmd|
      assert_predicate bin/cmd, :executable?, "missing #{cmd}"
    end

    # So must the plugins and output formats.
    %w[core dot_layout gd kitty neato_layout pango quartz rsvg vt webp].each do |plugin|
      assert_path_exists lib/"graphviz/libgvplugin_#{plugin}.dylib"
    end
    formats = shell_output("#{bin}/dot -Tnosuchformat /dev/null 2>&1", 1)[/one of: (.*)/, 1].split
    wanted = %w[bmp canon cgimage cmap cmapx cmapx_np dot dot_json eps exr fig gd gd2 gif gv icns ico imap
                imap_np ismap jp2 jpe jpeg jpg json json0 kitty kittyz pct pdf pic pict plain plain-ext png
                pov ps ps2 psd sgi svg svg_inline svgz tga tif tiff tk vrml vt vt-24bit vt-4up vt-6up
                vt-8up vt-8up2 wbmp webp xdot xdot1.2 xdot1.4 xdot_json]
    assert_empty wanted - formats

    # Render through cairo/pango, gd, quartz and webp, with an embedded SVG image.
    (testpath/"box.svg").write <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20"><rect width="20" height="20" fill="red"/></svg>
    SVG
    (testpath/"a.dot").write 'digraph G { a [label="中文 a"]; b [image="box.svg"]; a -> b }'
    { "png" => "\x89PNG", "png:gd" => "\x89PNG", "pdf" => "%PDF", "jpg:quartz" => "\xFF\xD8",
      "webp" => "RIFF" }.each do |format, magic|
      out = testpath/"out"
      warnings = shell_output("#{bin}/dot -T#{format} -o #{out} a.dot 2>&1")
      refute_match(/error|no loadimage/i, warnings) if format == "png"
      assert_equal magic.b, out.binread(magic.bytesize), format
    end
    assert_match "<svg", shell_output("#{bin}/dot -Tsvg a.dot")
    # neato's triangulated overlap removal needs gts.
    system bin/"neato", "-Goverlap=prism", "-Tsvg", "-o", "n.svg", "a.dot"

    # Only this formula's own libraries and system libraries may be linked.
    [*bin.children, *lib.glob("**/*.dylib"), *libexec.glob("lib/*.dylib")].each do |file|
      next if file.symlink? || file.binread(4) != "\xCF\xFA\xED\xFE".b

      linked = shell_output("otool -L #{file}").lines.drop(1).map { |l| l.strip.split.first }
      foreign = linked.reject { |p| p.start_with?("/usr/lib/", "/System/", "@rpath/") || p.include?("/graphviz/") }
      assert_empty foreign, "#{file} links outside libraries: #{foreign.join(", ")}"
    end
  end
end
