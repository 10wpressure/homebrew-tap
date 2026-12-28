class Adit < Formula
  desc "SQL client for scripts, AI agents and the terminal"
  homepage "https://github.com/10wpressure/adit"
  version "0.1.0"
  license any_of: ["MIT", "Apache-2.0"]

  if OS.mac?
    url "https://github.com/10wpressure/adit/releases/download/v#{version}/adit-aarch64-apple-darwin.tar.gz"
    sha256 "00b3f5a2ddfdfc5e69a363c8d678d1bf2201000631124c3a1566da743b358638"

    depends_on arch: :arm64
  else
    url "https://github.com/10wpressure/adit/releases/download/v#{version}/adit-x86_64-unknown-linux-gnu.tar.gz"
    sha256 "4ccd2602f0f6e32c7bf0a774016a2d77a475eb1f414220f9fc9f54f8dce5052b"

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
