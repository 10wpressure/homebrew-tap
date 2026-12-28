# Update only the version and checksums. Homebrew verifies both archives in CI.
require "json"
require "rubygems"

tool, file = ARGV
abort "Unknown formula" unless %w[adit cur].include?(tool)
release = JSON.parse(File.read(file))
version = release.fetch("tag_name").delete_prefix("v")
abort "Expected a stable version" unless version.match?(/\A\d+\.\d+\.\d+\z/) &&
                                         !release.fetch("draft") && !release.fetch("prerelease")

path = "Formula/#{tool}.rb"
formula = File.read(path)
current = formula[/^  version "(\d+\.\d+\.\d+)"$/, 1]
abort "Expected a newer release" unless current && Gem::Version.new(version) > Gem::Version.new(current)

formula.sub!(%Q(version "#{current}"), %Q(version "#{version}"))
%w[aarch64-apple-darwin x86_64-unknown-linux-gnu].each do |target|
  name = "#{tool}-#{target}.tar.gz"
  asset = release.fetch("assets").find { |item| item.fetch("name") == name }
  digest = asset&.fetch("digest")
  abort "Missing SHA256 for #{name}" unless digest&.match?(/\Asha256:[a-f0-9]{64}\z/)

  pattern = /(#{Regexp.escape(name)}"\n    sha256 ")[a-f0-9]{64}"/
  abort "Missing formula entry for #{name}" unless formula.sub!(pattern) { "#{$1}#{digest.delete_prefix("sha256:")}\"" }
end
File.write(path, formula)
