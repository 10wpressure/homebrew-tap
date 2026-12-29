require "digest"
require "open3"
require "rubygems/package"
require "stringio"
require "zlib"

module Cur
  TARGETS = %w[aarch64-apple-darwin x86_64-unknown-linux-gnu].freeze
  REQUIRED = %w[bin/cur install.sh config.example.toml LICENSE-APACHE LICENSE-MIT THIRD-PARTY-NOTICES].freeze

  def self.layout(bytes, root)
    files = {}
    Zlib::GzipReader.wrap(StringIO.new(bytes)) do |gzip|
      Gem::Package::TarReader.new(gzip).each do |entry|
        next if entry.directory?

        path = entry.full_name.delete_prefix("#{root}/")
        unless entry.file? && entry.full_name.start_with?("#{root}/") &&
               !files.key?(path) && (path.split("/", -1) & ["..", ".", ""]).empty?
          raise "Invalid entry in #{root}"
        end

        # Compare the installer itself, but allow the CLI and documentation to change.
        installer = entry.read if path == "install.sh"
        files[path] = [entry.header.mode & 0o111, installer]
        raise "Empty #{path} in #{root}" if REQUIRED.include?(path) && entry.size.zero?
      end
    end
    missing = REQUIRED - files.keys
    raise "Missing #{missing.join(', ')} in #{root}" unless missing.empty?
    %w[bin/cur install.sh].each do |path|
      raise "Non-executable #{path} in #{root}" if files[path].first.zero?
    end
    files
  end

  def self.archives(formula)
    version = formula[/^  version "(\d+\.\d+\.\d+)"$/, 1]
    raise "Missing cur version" unless version
    TARGETS.map do |target|
      root = "cur-#{target}"
      name = "#{root}.tar.gz"
      expected = formula[/#{Regexp.escape(name)}"\n    sha256 "([a-f0-9]{64})"/, 1]
      bytes = yield version, name
      raise "SHA256 mismatch for #{name}" unless Digest::SHA256.hexdigest(bytes) == expected

      layout(bytes, root)
    end
  end

  def self.linux_only?(previous, candidate, &download)
    current = archives(candidate, &download)
    metadata = /^  version "\d+\.\d+\.\d+"$|^    sha256 "[a-f0-9]{64}"$/
    return false unless previous.gsub(metadata, "") == candidate.gsub(metadata, "")

    begin
      current == archives(previous, &download)
    rescue StandardError => e
      warn "Cannot compare the previous release. Running both platforms. #{e.message}"
      false
    end
  end
end

if $PROGRAM_NAME == __FILE__
  linux_only = Cur.linux_only?(STDIN.read, File.read("Formula/cur.rb")) do |version, name|
    url = "https://github.com/10wpressure/cur/releases/download/v#{version}/#{name}"
    bytes, status = Open3.capture2("curl", "-fsSL", "--max-time", "60", "--retry", "2",
                                  "--max-filesize", "33554432", url, binmode: true)
    raise "Could not download #{name}" unless status.success?

    bytes
  end
  puts "linux_only=#{linux_only}"
end
