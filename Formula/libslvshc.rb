class Libslvshc < Formula
  desc "SolveSpace constraint solver library, HobbyCAD fork"
  homepage "https://github.com/ayourk/solvespace"
  # Replaces libslvs (3.2p1) from the fork's 3.3hc release on. The source is
  # the fork's own release tarball, which carries its version and commit in
  # CMakeLists.txt, so nothing here patches the source; it is the same file
  # as the PPA's slvshc orig. libslvshc and libslvs install side by side.
  url "https://github.com/ayourk/solvespace/releases/download/v3.3hc.2026.12.01/solvespace-3.3hc.2026.12.01.tar.xz"
  version "3.3hc.2026.12.01"
  sha256 "ea3405efbce7870e11b99e6618cadac62e23ab49187103bd61571c3c33b4175f"
  license "GPL-3.0-or-later"

  depends_on "cmake" => :build
  depends_on "eigen"

  def install
    # A library-only build needs only Eigen: the other vendored libraries are
    # configured for SolveSpace's GUI and command line alone.
    system "cmake", "-S", ".", "-B", "build",
           *std_cmake_args,
           "-DENABLE_GUI=OFF",
           "-DENABLE_CLI=OFF",
           "-DENABLE_OPENMP=OFF",
           "-DENABLE_TESTS=OFF",
           "-DFORCE_VENDORED_Eigen3=OFF"
    system "cmake", "--build", "build", "--target", "slvs"
    system "cmake", "--install", "build", "--component", "slvs"
  end

  test do
    # Proves the installed header is the fork's (stock slvs.h has no
    # SLVS_CHECK_ABI) and that the library loaded matches it.
    (testpath/"test.c").write <<~C
      #include <slvs.h>
      #include <stdio.h>
      int main(void) {
        if (!SLVS_CHECK_ABI()) return 1;
        printf("%s %s\\n", SLVS_VERSION_STRING, Slvs_GetVersion());
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}/slvshc", "-L#{lib}", "-lslvshc", "-o", "test"
    assert_match "3.3hc #{version}", shell_output("./test")
  end
end
