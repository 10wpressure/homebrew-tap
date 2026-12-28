class Cur < Formula
  desc "Convert fiat currencies and cryptocurrencies from the command line"
  homepage "https://github.com/10wpressure/cur"
  version "0.1.1"
  license any_of: ["MIT", "Apache-2.0"]

  on_macos do
    url "https://github.com/10wpressure/cur/releases/download/v#{version}/cur-aarch64-apple-darwin.tar.gz"
    sha256 "782a24cd7ffaf5740fc6658c4b54ab97d0f8a57fff94e78eca311cb06a478b9f"

    depends_on arch: :arm64
  end

  on_linux do
    url "https://github.com/10wpressure/cur/releases/download/v#{version}/cur-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "6161ac01d0b1eb58cf2aaf832360cf0a3ec8616ff43546ad3637e8abb9418096"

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
