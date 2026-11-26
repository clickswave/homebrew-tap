class Crossfyre < Formula
  desc "Security testing platform client with a local capture proxy"
  homepage "https://crossfyre.io/toolchain"
  # One tarball per system and arch. on_intel and on_arm blocks cannot hold a url, so
  # this is the conditional Homebrew leaves to taps.
  if OS.mac? && Hardware::CPU.arm?
    url "https://bins.crossfyre.io/crossfyre/v0.1.47/crossfyre-v0.1.47-darwin-aarch64.tar.gz"
    sha256 "c35d0fe312cda2fd6e175e029f3916afa52f71364b8a2c3f1801fb77b2f8abaa"
  elsif OS.mac?
    url "https://bins.crossfyre.io/crossfyre/v0.1.47/crossfyre-v0.1.47-darwin-x86_64.tar.gz"
    sha256 "eb9c841ccdb64439c90dea13e82699826a29d8b5718f20ac9bf2847ea955d7d6"
  elsif Hardware::CPU.arm?
    url "https://bins.crossfyre.io/crossfyre/v0.1.47/crossfyre-v0.1.47-linux-aarch64.tar.gz"
    sha256 "6adfa1178ae9fdc9355f024571879d43d7ae83f4afd46fd6a2109d82b7f6fe63"
  else
    url "https://bins.crossfyre.io/crossfyre/v0.1.47/crossfyre-v0.1.47-linux-x86_64.tar.gz"
    sha256 "72e774b929fa913cdc0e607a64094f459d553ee53dfb00deb48aacef33e5ab3c"
  end
  version "0.1.47"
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
