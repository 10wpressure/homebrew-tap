require "minitest/autorun"
require_relative "check"

class CurTest < Minitest::Test
  def setup
    @downloads = {}
    @previous = release("1.0.0")
    @download = ->(version, name) { @downloads.fetch([version, name]) }
  end

  def release(version)
    formula = File.read(File.expand_path("../../Formula/cur.rb", __dir__))
    formula.sub!(/^  version ".*"$/, %Q(  version "#{version}"))
    Cur::TARGETS.each do |target|
      root = "cur-#{target}"
      files = Cur::REQUIRED.to_h { |path| [path, path == "bin/cur" ? version : path] }
      yield files if block_given? && target.include?("darwin")
      tar = StringIO.new("".b)
      Gem::Package::TarWriter.new(tar) do |archive|
        files.each do |path, data|
          archive.add_file_simple("#{root}/#{path}", 0o755, data.bytesize) { |io| io.write(data) }
        end
      end
      bytes = Zlib.gzip(tar.string)
      @downloads[[version, "#{root}.tar.gz"]] = bytes
      formula.sub!(/(#{Regexp.escape(root)}\.tar\.gz"\n    sha256 ")[a-f0-9]{64}/) do
        Regexp.last_match(1) + Digest::SHA256.hexdigest(bytes)
      end
    end
    formula
  end

  def test_version_and_hashes_only
    assert Cur.linux_only?(@previous, release("1.0.1"), &@download)
  end

  def test_unavailable_previous_release_requires_both_platforms
    @downloads.clear
    _, warning = capture_io do
      refute Cur.linux_only?(@previous, release("1.0.1"), &@download)
    end
    assert_match(/previous release/, warning)
  end

  def test_full_test_on_changes
    refute Cur.linux_only?(@previous, release("1.0.1").sub("bin.install", "libexec.install"), &@download)
    changed = release("1.0.1") { |files| files["install.sh"] = "new installer" }
    refute Cur.linux_only?(@previous, changed, &@download)
    extra = release("1.0.1") { |files| files["extra"] = "new file" }
    refute Cur.linux_only?(@previous, extra, &@download)
  end

  def test_bad_candidate_blocks_the_update
    wrong = release("1.0.1").sub(/[a-f0-9]{64}/, "0" * 64)
    error = assert_raises(RuntimeError) { Cur.linux_only?(@previous, wrong, &@download) }
    assert_match(/SHA256 mismatch/, error.message)
    missing = release("1.0.1") { |files| files.delete("bin/cur") }
    error = assert_raises(RuntimeError) { Cur.linux_only?(@previous, missing, &@download) }
    assert_match(%r{Missing bin/cur}, error.message)
  end
end
