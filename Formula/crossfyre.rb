class Crossfyre < Formula
  desc "Security testing platform client with a local capture proxy"
  homepage "https://crossfyre.io/toolchain"
  # One tarball per system and arch. on_intel and on_arm blocks cannot hold a url, so
  # this is the conditional Homebrew leaves to taps.
  if OS.mac? && Hardware::CPU.arm?
    url "https://bins.crossfyre.io/crossfyre/v0.1.45/crossfyre-v0.1.45-darwin-aarch64.tar.gz"
    sha256 "a0f30b0bdf71fab3caf3a0f3fe38a1a249b8c14a91f147a179a13feaad1dc81d"
  elsif OS.mac?
    url "https://bins.crossfyre.io/crossfyre/v0.1.45/crossfyre-v0.1.45-darwin-x86_64.tar.gz"
    sha256 "a0deb061f981977019dd6e04347eb05cc01d44b1f2fae7048c9e0362283a4c87"
  elsif Hardware::CPU.arm?
    url "https://bins.crossfyre.io/crossfyre/v0.1.45/crossfyre-v0.1.45-linux-aarch64.tar.gz"
    sha256 "b9f4ce89859aa5ede8839816b169cd7aafc8bf80c4e101bacb3588324843f47b"
  else
    url "https://bins.crossfyre.io/crossfyre/v0.1.45/crossfyre-v0.1.45-linux-x86_64.tar.gz"
    sha256 "42701ebc374014801f2da46331198fc2b8212de63f549848f389ea09c9261bad"
  end
  version "0.1.45"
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
