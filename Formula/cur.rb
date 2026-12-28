class Cur < Formula
  desc "Convert fiat currencies and cryptocurrencies from the command line"
  homepage "https://github.com/10wpressure/cur"
  version "0.1.2"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    url "https://github.com/10wpressure/cur/releases/download/v#{version}/cur-aarch64-apple-darwin.tar.gz"
    sha256 "3ebce40a0d99c6aa423aa46d43cfb66af142f6e45a791818776da2aa0b8a9e6a"

    depends_on arch: :arm64
  end

  on_linux do
    url "https://github.com/10wpressure/cur/releases/download/v#{version}/cur-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "7fe87f32c8c6cea34c4848dc0087ebd9a38bdd6c3de2403c8ff8ed9dd0911499"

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
