class Cur < Formula
  desc "Convert fiat currencies and cryptocurrencies from the command line"
  homepage "https://github.com/10wpressure/cur"
  version "0.3.0"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    url "https://github.com/10wpressure/cur/releases/download/v#{version}/cur-aarch64-apple-darwin.tar.gz"
    sha256 "83042c54a56f20326555b972551ef6a352a79e215da4d5100be9baceda468234"

    depends_on arch: :arm64
  end

  on_linux do
    url "https://github.com/10wpressure/cur/releases/download/v#{version}/cur-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "bdae8b69b3d03612e349262e8fb36dd861b814cd7cfadcc7ca0cca6e9ecbfa1d"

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
