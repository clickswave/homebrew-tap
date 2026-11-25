class Crossfyre < Formula
  desc "Security testing platform client with a local capture proxy"
  homepage "https://crossfyre.io/toolchain"
  # One tarball per system and arch. on_intel and on_arm blocks cannot hold a url, so
  # this is the conditional Homebrew leaves to taps.
  if OS.mac? && Hardware::CPU.arm?
    url "https://bins.crossfyre.io/crossfyre/v0.1.46/crossfyre-v0.1.46-darwin-aarch64.tar.gz"
    sha256 "d6d8e2c198fecd98257677c7d938633dca9e7b9570fb497c6bd640dfbd2eb296"
  elsif OS.mac?
    url "https://bins.crossfyre.io/crossfyre/v0.1.46/crossfyre-v0.1.46-darwin-x86_64.tar.gz"
    sha256 "16b9c00c328205bef42f21a9c81f4080531a560b8387da1e3d64b225158fcbb5"
  elsif Hardware::CPU.arm?
    url "https://bins.crossfyre.io/crossfyre/v0.1.46/crossfyre-v0.1.46-linux-aarch64.tar.gz"
    sha256 "60f225b6652049db6eaace47473230c5c27aee4c69105e640c2c4370b9c4490c"
  else
    url "https://bins.crossfyre.io/crossfyre/v0.1.46/crossfyre-v0.1.46-linux-x86_64.tar.gz"
    sha256 "c57b4969dd3a23cb696f59e89e81f22a90e97b4a6149f8e7f7f97487fc30ef80"
  end
  version "0.1.46"
  license "Apache-2.0"

  livecheck do
    url "https://bins.crossfyre.io/crossfyre/latest.json"
    strategy :json do |json|
      json["version"]
    end
  end

  def install
    libexec.install "crossfyre"
    bin.install_symlink libexec/"crossfyre"

    # Tells crossfyre that Homebrew owns the CLI, so `crossfyre update` leaves it
    # to `brew upgrade`. cli_path is the name that survives an upgrade, unlike the
    # versioned path in the Cellar. crossfyre ignores the file if its directory is
    # writable by group or others, as a umask of 002 would leave it.
    (lib/"crossfyre/packaging.json").write <<~JSON
      {"manager": "brew", "owns": ["crossfyre"], "cli_path": "#{opt_bin}/crossfyre"}
    JSON
    chmod 0755, lib/"crossfyre"

    prefix.install "LICENSE", "THIRD-PARTY-NOTICES"
  end

  def caveats
    <<~EOS
      crossfyre from Homebrew runs as your own user. To run this machine as a
      Crossfyre node, install crossfyre with the installer or apt instead:
        https://crossfyre.io/docs/install
    EOS
  end

  test do
    assert_equal "crossfyre #{version}", shell_output("#{bin}/crossfyre --version").strip
  end
end
