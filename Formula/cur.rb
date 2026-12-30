class Cur < Formula
  desc "Convert fiat currencies and cryptocurrencies from the command line"
  homepage "https://github.com/10wpressure/cur"
  version "0.2.0"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    url "https://github.com/10wpressure/cur/releases/download/v#{version}/cur-aarch64-apple-darwin.tar.gz"
    sha256 "c9e74efb56b7cb29a009690e115206c7745c79864f05b25c549c99f467cd7db2"

    depends_on arch: :arm64
  end

  on_linux do
    url "https://github.com/10wpressure/cur/releases/download/v#{version}/cur-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "b07445b248ab635d34557772e8b0edbb321003c6bfc5180d882a3d6aeeb44efc"

    depends_on arch: :x86_64
    depends_on "curl"
  end

  def install
    # Releases through 0.1.1 placed cur at the archive root.
    bin.install (File.exist?("bin/cur") ? "bin/cur" : "cur")
    pkgshare.install "config.example.toml", "LICENSE-APACHE", "LICENSE-MIT", "THIRD-PARTY-NOTICES"
  end

  test do
    assert_equal "cur #{version}", shell_output("#{bin}/cur --version").strip
    assert_match "cur search", shell_output("#{bin}/cur --help")
  end
end
