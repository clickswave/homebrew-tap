class Crossfyre < Formula
  desc "Security testing platform client with a local capture proxy"
  homepage "https://crossfyre.io/toolchain"
  # One tarball per system and arch. on_intel and on_arm blocks cannot hold a url, so
  # this is the conditional Homebrew leaves to taps.
  if OS.mac? && Hardware::CPU.arm?
    url "https://bins.crossfyre.io/crossfyre/v0.1.48/crossfyre-v0.1.48-darwin-aarch64.tar.gz"
    sha256 "bb623c48e0ff2d5351f991a3f38221ff352eac6c5a123177cf5be6b64635c05b"
  elsif OS.mac?
    url "https://bins.crossfyre.io/crossfyre/v0.1.48/crossfyre-v0.1.48-darwin-x86_64.tar.gz"
    sha256 "83a85ffa4afb5baacc9f523c719a5f533bd02ef195447f0f1f1f4168c8a36cc6"
  elsif Hardware::CPU.arm?
    url "https://bins.crossfyre.io/crossfyre/v0.1.48/crossfyre-v0.1.48-linux-aarch64.tar.gz"
    sha256 "31dadb2fa54ba42ce6a33ccff45b32f9f65b3166772931416eba3c7f6e0a55b6"
  else
    url "https://bins.crossfyre.io/crossfyre/v0.1.48/crossfyre-v0.1.48-linux-x86_64.tar.gz"
    sha256 "fce7eab4485e16204cb8f4125c248121f5c5d69b93973fc709cfed8923adade6"
  end
  version "0.1.48"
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
