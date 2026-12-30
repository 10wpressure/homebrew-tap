class Adit < Formula
  desc "SQL client for scripts, AI agents and the terminal"
  homepage "https://github.com/10wpressure/adit"
  version "0.2.0"
  license any_of: ["MIT", "Apache-2.0"]

  if OS.mac?
    url "https://github.com/10wpressure/adit/releases/download/v#{version}/adit-aarch64-apple-darwin.tar.gz"
    sha256 "870d1c640f3fe48a6736bfb375d4b2c6b765ec616bf4d45e0a923ce65e6ef627"

    depends_on arch: :arm64
  else
    url "https://github.com/10wpressure/adit/releases/download/v#{version}/adit-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "4fd451c8cee44a98886e50605e4d7dfca2dd3c845a24eea2f804dd8b7765719b"

    depends_on arch: :x86_64
  end

  def install
    bin.install "adit"
    pkgshare.install "LICENSE-APACHE", "LICENSE-MIT", "THIRD-PARTY-NOTICES.txt", "sources"
  end

  test do
    assert_equal "adit #{version}", shell_output("#{bin}/adit --version").strip
    (testpath/"adit").mkpath
    (testpath/"adit/config.toml").write <<~TOML
      [profiles.demo]
      backend = "sqlite"
      url = "#{testpath}/demo.db"
    TOML
    chmod 0600, testpath/"adit/config.toml"
    touch testpath/"demo.db"
    ENV["XDG_CONFIG_HOME"] = testpath.to_s
    assert_equal "answer\n42", shell_output("#{bin}/adit query -p demo -f csv 'select 42 as answer'").strip
  end
end
