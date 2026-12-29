class Adit < Formula
  desc "SQL client for scripts, AI agents and the terminal"
  homepage "https://github.com/10wpressure/adit"
  version "0.1.1"
  license any_of: ["MIT", "Apache-2.0"]

  if OS.mac?
    url "https://github.com/10wpressure/adit/releases/download/v#{version}/adit-aarch64-apple-darwin.tar.gz"
    sha256 "898287c497b342cab16daf977ce2e44446fda825420a7e4bb5f28a3ee45b9e00"

    depends_on arch: :arm64
  else
    url "https://github.com/10wpressure/adit/releases/download/v#{version}/adit-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "6f61e1bbb557788e674c2b989e82e1f9a1cb175abe6a9ff3bd5b095c4e5e5f96"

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
